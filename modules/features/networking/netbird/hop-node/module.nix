{den, ...}: let
  hop = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (builtins) attrValues elem map toString;
    inherit (lib) types mkOption mapAttrs;

    hops = config.niksos.netbird.hopNodes;
    priority = types.ints.between 1 32764;
  in {
    options.niksos.netbird.hopNodes = mkOption {
      default = {};
      description = "IPv4 transit policies keyed by systemd unit name. These neither enroll nor advertise an exit peer.";
      type = types.attrsOf (types.submodule {
        options = {
          ingressInterface = mkOption {type = types.strMatching "[a-zA-Z0-9_.-]{1,15}";};
          upstreamTable = mkOption {type = types.ints.between 1 252000000;};
          rulePriority = mkOption {type = priority;};
        };
      });
    };

    config = {
      assertions = map (hop: {
        assertion = !(elem hop.upstreamTable [253 254 255]);
        message = "A NetBird hop requires a separate upstream route table.";
      }) (attrValues hops);

      systemd.services =
        mapAttrs (_: hop: let
          ingress = hop.ingressInterface;
          lookup = toString hop.rulePriority;
          reject = toString (hop.rulePriority + 1);
          table = toString hop.upstreamTable;
        in {
          path = with pkgs; [iproute2];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };

          script = ''
            ip -4 rule add pref ${reject} iif ${ingress} unreachable
            ip -4 rule add pref ${lookup} iif ${ingress} lookup ${table}
          '';
          preStop = ''
            ip -4 rule del pref ${lookup} iif ${ingress} lookup ${table} || true
            ip -4 rule del pref ${reject} iif ${ingress} unreachable || true
          '';
        })
        hops;
    };
  };

  isolatedTransit = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (builtins) listToAttrs toJSON toString;
    inherit (lib) genAttrs mapAttrs mapAttrsToList mkForce mkIf mkOption optional optionalAttrs types;
    inherit (pkgs) systemd;
    inherit (den.lib.niksos) netbirdManagementUrl netbirdSetupLogin;
    inherit (cfg) bridge entry upstream managementAddress uplink resolver tunnel wireguardPort;

    cfg = config.niksos.netbird.isolatedTransit;
    internalInterfaces = ["ve-${entry}" "ve-${upstream}"];

    controlPlane = config.niksos.netbird.controlPlane or {};
    ingress = controlPlane.ingress or null;
    turn = controlPlane.turn or null;

    relayPort = ingress.relayTlsPort or null;
    localRelay = relayPort != null && relayPort != 443 && ingress.address == managementAddress;
    localTurn = turn != null && turn.address == managementAddress;

    entryTransit = cfg.entryLeg.transitAddress;
    upstreamTransit = cfg.upstreamLeg.transitAddress;
    legs = {
      ${entry} = cfg.entryLeg // {isEntry = true;};
      ${upstream} = cfg.upstreamLeg // {isEntry = false;};
    };

    loginUnit = leg: "netbird-${leg.client}-login";
    domesticMark = "0x40000000";
    name = mkOption {type = types.strMatching "[a-zA-Z0-9_.-]+";};
    ipv4 = mkOption {type = types.strMatching "[0-9.]+";};
    leg = mkOption {
      type = types.submodule {
        options = {
          peer = name;
          client = name;
          hostAddress = ipv4;
          localAddress = ipv4;
          transit = name;
          transitAddress = ipv4;
          setupKeyFile = mkOption {type = types.strMatching "/.+";};
        };
      };
    };

    relayLoopbackRule = ''
      oifname "lo" ip saddr 127.0.0.1 ip daddr 127.128.0.0/9 udp sport ${toString wireguardPort} udp dport 3128 meta mark 0x1bd00 accept
    '';
  in {
    options.niksos.netbird.isolatedTransit = mkOption {
      default = null;
      type = types.nullOr (types.submodule {
        options = {
          entry = name;
          upstream = name;
          bridge = name;
          uplink = name;
          tunnel = name;
          managementAddress = ipv4;
          managementDomain = name;
          resolver = ipv4;
          wireguardPort = mkOption {type = types.port;};
          entryLeg = leg;
          upstreamLeg = leg;
          stateVersion = mkOption {type = types.str;};
          directPrefixFile = mkOption {
            type = types.nullOr types.path;
            default = null;
          };

          directPrefixes = mkOption {
            type = types.listOf types.str;
            default = [];
          };
        };
      });
    };

    config = mkIf (cfg != null) {
      assertions = [
        {
          assertion = entry != upstream && cfg.entryLeg.transitAddress != cfg.upstreamLeg.transitAddress;
          message = "Isolated NetBird transit requires distinct containers and transit addresses.";
        }
      ];

      networking = {
        bridges.${bridge}.interfaces = [];

        nat = {
          inherit internalInterfaces;

          enable = true;
          externalInterface = uplink;
        };

        firewall.interfaces = genAttrs internalInterfaces (_: {
          allowedTCPPorts = [443] ++ optional localRelay relayPort;
          allowedUDPPorts = optional localTurn turn.port;
          allowedUDPPortRanges = optional localTurn turn.relayPorts;
        });
      };

      systemd.services =
        listToAttrs (mapAttrsToList (name: leg: let
            containerUnit = "container@${name}.service";
          in {
            name = "${name}-enroll";
            value = {
              wantedBy = [containerUnit];
              requires = [containerUnit];
              after = [containerUnit];
              partOf = [containerUnit];
              serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
                TimeoutStartSec = "2min";
                ExecStart = "${systemd}/bin/systemctl --machine=${name} start ${loginUnit leg}.service";
              };
            };
          })
          legs)
        // listToAttrs (mapAttrsToList (name: _: {
            name = "container@${name}";
            value = {
              requires = ["${bridge}-netdev.service"];
              after = ["${bridge}-netdev.service"];
            };
          })
          legs);
      containers =
        mapAttrs (_: leg: {
          inherit (leg) hostAddress localAddress;

          autoStart = true;
          privateNetwork = true;
          enableTun = true;

          extraVeths.${leg.transit} = {
            hostBridge = bridge;
            localAddress = "${leg.transitAddress}/30";
          };

          bindMounts."/run/netbird-setup-key" = {
            hostPath = leg.setupKeyFile;
            isReadOnly = true;
          };

          config = {
            config,
            pkgs,
            ...
          }: let
            inherit (pkgs) python3 runCommand writeText;

            prefixes =
              if cfg.directPrefixFile == null
              then writeText "netbird-direct-empty" ""
              else cfg.directPrefixFile;
            directOverrides = writeText "netbird-transit-direct.json" (toJSON cfg.directPrefixes);

            elements = runCommand "netbird-transit-prefixes" {} ''
              ${python3}/bin/python3 -I - ${prefixes} ${directOverrides} "$out" <<'PY'
              import ipaddress
              import json
              import sys
              from pathlib import Path

              source, overrides, output = map(Path, sys.argv[1:])
              prefixes = [ipaddress.IPv4Network(line) for line in source.read_text().splitlines() if line.strip()]
              prefixes.extend(map(ipaddress.IPv4Network, json.loads(overrides.read_text())))
              if any(prefix.prefixlen == 0 for prefix in prefixes):
                  raise SystemExit("Direct egress cannot include the default route")
              elements = ",".join(map(str, ipaddress.collapse_addresses(prefixes)))
              members = f"elements = {{ {elements} }}; " if elements else ""
              output.write_text(f"set domestic {{ type ipv4_addr; flags interval; auto-merge; {members}}}\n")
              PY
            '';
            environment = {
              NB_MANAGEMENT_URL = "https://${cfg.managementDomain}";
              NB_HOSTNAME = leg.peer;
              NB_DISABLE_DNS = "true";
              NB_DISABLE_CLIENT_ROUTES =
                if leg.isEntry
                then "true"
                else "false";
            };

            policy = "netbird-auto-policy.service";
            nonPublic = "{ 0.0.0.0/8, 10.0.0.0/8, 100.64.0.0/10, 127.0.0.0/8, 169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16, 224.0.0.0/3 }";
          in {
            system.stateVersion = cfg.stateVersion;
            boot.kernel.sysctl = {
              "net.ipv4.ip_forward" = 1;
              "net.ipv4.conf.all.send_redirects" = 0;
              "net.ipv4.conf.default.send_redirects" = 0;
            };

            networking = {
              enableIPv6 = false;
              nameservers = [resolver];

              hosts.${managementAddress} = [cfg.managementDomain];
              useHostResolvConf = false;
              firewall.checkReversePath = mkForce false;
              nftables = {
                enable = true;
                tables.netbird-auto = {
                  family = "ip";
                  content =
                    if leg.isEntry
                    then ''
                      include "${elements}"
                      chain classify {
                        type filter hook prerouting priority -140; policy accept;
                        iifname "${tunnel}" ip daddr @domestic meta mark set meta mark | ${domesticMark}
                      }
                      chain guard {
                        type filter hook postrouting priority -10; policy accept;
                        ${relayLoopbackRule}
                        iifname "${tunnel}" ip daddr ${nonPublic} drop
                        iifname "${tunnel}" oifname "eth0" ip daddr @domestic accept
                        iifname "${tunnel}" oifname "${leg.transit}" accept
                        iifname "${tunnel}" drop
                        iifname "${leg.transit}" oifname "${tunnel}" ct state established,related accept
                        iifname "${leg.transit}" drop
                      }
                      chain nat {
                        type nat hook postrouting priority 90; policy accept;
                        iifname "${tunnel}" oifname "${leg.transit}" masquerade
                        iifname "${tunnel}" oifname "eth0" ip daddr @domestic masquerade
                      }
                    ''
                    else ''
                      chain guard {
                        type filter hook postrouting priority -10; policy accept;
                        ${relayLoopbackRule}
                        iifname "${leg.transit}" ip daddr ${nonPublic} drop
                        iifname "${leg.transit}" oifname "${tunnel}" ip saddr ${entryTransit} accept
                        iifname "${leg.transit}" drop
                        iifname "${tunnel}" oifname "${leg.transit}" ct state established,related accept
                        iifname "${tunnel}" drop
                      }
                      chain nat {
                        type nat hook postrouting priority 90; policy accept;
                        iifname "${leg.transit}" oifname "${tunnel}" masquerade
                      }
                    '';
                };
              };
            };

            imports = [hop];
            niksos.netbird.hopNodes = optionalAttrs (!leg.isEntry) {
              netbird-hop-policy = {
                ingressInterface = leg.transit;
                upstreamTable = 7120;
                rulePriority = 82;
              };
            };

            services = {
              resolved.enable = false;
              netbird = {
                useRoutingFeatures =
                  if leg.isEntry
                  then "server"
                  else "client";
                clients.${leg.client} = {
                  inherit environment;

                  interface = tunnel;
                  port = wireguardPort;

                  config.ManagementURL = netbirdManagementUrl "https://${cfg.managementDomain}";
                  login = {
                    enable = true;
                    setupKeyFile = "/run/netbird-setup-key";
                  };
                };
              };
            };

            systemd.services = {
              "netbird-${leg.client}" = {
                after = [policy] ++ optional (!leg.isEntry) "netbird-hop-policy.service";
                requires = [policy] ++ optional (!leg.isEntry) "netbird-hop-policy.service";
                environment = optionalAttrs (!leg.isEntry) {
                  NB_LAZY_CONN = "false";
                };
              };

              ${loginUnit leg} =
                (netbirdSetupLogin config.services.netbird.clients.${leg.client} "/run/netbird-setup-key")
                // {
                  inherit environment;

                  wantedBy = mkForce [];
                };
              netbird-auto-policy = {
                after = ["network-online.target" "nftables.service"];
                wants = ["network-online.target"];
                requires = ["nftables.service"];
                path = with pkgs; [iproute2];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                };

                script =
                  ''
                    for address in ${managementAddress} ${resolver}; do
                      ip route replace "$address/32" via ${leg.hostAddress} dev eth0 onlink src ${leg.localAddress} table 229
                    done
                    ip rule add pref 79 iif lo lookup 229
                  ''
                  + (
                    if leg.isEntry
                    then ''
                      ip route replace default via ${upstreamTransit} dev ${leg.transit} table 230
                      ip rule add pref 81 iif ${tunnel} fwmark ${domesticMark}/${domesticMark} lookup main
                      ip rule add pref 82 iif ${tunnel} lookup 230
                      ip rule add pref 83 iif ${tunnel} unreachable
                    ''
                    else ''
                      ip rule add pref 78 iif ${tunnel} to ${entryTransit}/32 lookup main
                    ''
                  );
                preStop =
                  ''
                    ip rule del pref 79 || true
                    ip route flush table 229
                  ''
                  + (
                    if leg.isEntry
                    then ''
                      for pref in 81 82 83; do ip rule del pref "$pref" || true; done
                      ip route flush table 230
                    ''
                    else ''
                      ip rule del pref 78 || true
                    ''
                  );
              };
            };
          };
        })
        legs;
    };
  };
in {
  den.aspects.netbird-hop-node = {
    os = {
      imports = [hop isolatedTransit];
    };
  };
}
