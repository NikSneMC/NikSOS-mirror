{
  name,
  site,
  pkgs,
  renderer,
  icons,
  nixosConfigurations,
  modules ? [],
}: let
  inherit (pkgs) lib;
  inherit (builtins) concatLists concatStringsSep elem map mapAttrs;
  inherit (lib) filterAttrs mapAttrsToList mkMerge optional optionalAttrs toUpper;
  inherit (site) gateway ingress backend bootstrap hosts networks;
  placement = import ./placement.nix {inherit lib;} site;
  inherit (placement) enrolledExits;
  topologyModule = renderer.nixosModules.default;
  vpnNetwork = site.overlay;
  inherit (icons) netbirdIcon;
  bootstrapNetwork = "${name}-bootstrap";

  bootstrapInterface = endpoint: otherHost: {
    addresses = [endpoint.address];
    network = bootstrapNetwork;
    type = "wireguard";
    virtual = true;
    physicalConnections = [
      {
        node = otherHost;
        interface = bootstrap.interface;
      }
    ];
  };

  interfaces = host:
    mapAttrs (_: address: {
      addresses = [address];
      network = host.lan.network;
    }) (host.lan.addresses or {})
    // optionalAttrs (host ? uplink) {
      ${host.uplink.interface} = {
        addresses = [host.uplink.address];
        inherit (host.uplink) network;
      };
    }
    // mapAttrs (_: address: {
      addresses = [address];
      network = vpnNetwork;
      virtual = true;
      type = "wireguard";
      icon = netbirdIcon;
    }) (host.vpn or {});

  renderHost = id: host: let
    on = target: config: optional (target == id) config;
    services =
      [
        (on ingress.host {
          topology.self = {
            interfaces.${bootstrap.interface} = bootstrapInterface bootstrap.listener backend.host;
            services = {
              netbird-ingress = {
                icon = netbirdIcon;
                name = "NetBird ingress";
                info = gateway;
              };

              netbird-relay = {
                icon = netbirdIcon;
                name = "NetBird relay";
                info = gateway;
              };

              netbird-turn = {
                icon = netbirdIcon;
                name = "TURN";
                info = gateway;
              };
            };
          };
        })
        (on backend.host {
          topology.self = {
            interfaces.${bootstrap.interface} = bootstrapInterface bootstrap.dialer ingress.host;
            services.netbird-management = {
              icon = netbirdIcon;
              name = "NetBird management and signal";
              info = backend.dnsDomain or gateway;
            };
          };
        })
      ]
      ++ optional (site ? reverseProxy) (on backend.host {
        topology.self.services.netbird-proxy = {
          name = "NetBird reverse proxy";
          info = site.reverseProxy.domain;
          icon = netbirdIcon;
        };
      })
      ++ mapAttrsToList (region: exit:
        on exit.host {
          topology.self.services."netbird-exit-${region}" = {
            icon = netbirdIcon;
            name = "NetBird exit (${toUpper region})";
            info =
              if exit.skipAutoApply
              then "Opt-in default route"
              else "Automatically selected default route";
          };
        })
      enrolledExits
      ++ optional placement.lan (on site.lan.host {
        topology.self.services.netbird-lan = {
          icon = netbirdIcon;
          name = "NetBird LAN router";
          info = concatStringsSep ", " site.lan.listenInterfaces;
        };
      })
      ++ optional placement.transit (let
        inherit (site.auto.settings) entry upstream entryLeg upstreamLeg bridge tunnel;
        transitNetwork = "${name}-auto-transit";
        guestId = container: "${site.auto.host}-${container}";
        legs = {
          ${entry} = entryLeg;
          ${upstream} = upstreamLeg;
        };

        bridgePorts = [bridge entryLeg.transit upstreamLeg.transit];
        sharesTransit = interface: elem interface bridgePorts;
        upstreamExit = site.exits.${site.auto.upstreamExit};
      in
        on site.auto.host {
          topology.self.interfaces = mkMerge ([
              {
                ${bridge} = {
                  network = transitNetwork;
                  virtual = true;
                  sharesNetworkWith = [sharesTransit];
                };
              }
            ]
            ++ mapAttrsToList (container: leg: {
              "ve-${container}" = {
                addresses = ["${leg.hostAddress}/32"];
                network = "${transitNetwork}-${container}-host";
              };

              ${leg.transit} = {
                virtual = true;
                sharesNetworkWith = [sharesTransit];
              };
            })
            legs);

          containers =
            mapAttrs (container: leg: {
              config = {
                imports = [topologyModule];
                topology = {
                  id = guestId container;

                  self = {
                    interfaces = {
                      ${tunnel} = {
                        addresses = [site.auto.addresses.${container}];
                        network = vpnNetwork;
                        type = "wireguard";
                        icon = netbirdIcon;
                        virtual = true;
                        physicalConnections = optional (container == upstream) {
                          node = upstreamExit.host;
                          interface = upstreamExit.interface or "netbird0";
                        };
                      };

                      eth0 = {
                        addresses = ["${leg.localAddress}/32"];
                        network = "${transitNetwork}-${container}-host";
                        physicalConnections = [
                          {
                            node = site.auto.host;
                            interface = "ve-${container}";
                          }
                        ];
                      };

                      ${leg.transit} = {
                        addresses = ["${leg.transitAddress}/30"];
                        network = transitNetwork;
                        physicalConnections = [
                          {
                            node = site.auto.host;
                            interface = leg.transit;
                          }
                        ];
                      };
                    };

                    services.netbird-auto = {
                      icon = netbirdIcon;
                      name =
                        if container == entry
                        then "NetBird Auto exit"
                        else "NetBird Auto upstream";
                      info =
                        if container == entry
                        then "Default route; domestic prefixes exit locally"
                        else "Non-domestic traffic via ${toUpper site.auto.upstreamExit}";
                    };
                  };
                };
              };
            })
            legs;
        });
  in
    nixosConfigurations.${id}.extendModules {
      modules = [topologyModule {topology.self.interfaces = interfaces host;}] ++ concatLists services;
    };

  networkModule = {config, ...}: let
    inherit (config.lib.topology) mkConnection mkInternet mkDevice mkSwitch mkRouter;
    constructors = {
      device = mkDevice;
      router = mkRouter;
      switch = mkSwitch;
    };
    physical = mapAttrs (_: node:
      constructors.${node.kind} node.name ({
          inherit (node) connections interfaceGroups;
          interfaces = mapAttrs (_: network: {inherit network;}) node.interfaces;
        }
        // optionalAttrs (node ? info) {inherit (node) info;}
        // optionalAttrs (node ? preferredType) {renderer.preferredType = node.preferredType;})) (site.physical or {});

    uplinks = network:
      hosts
      |> filterAttrs (_: host: host.uplink.network or null == network)
      |> mapAttrsToList (id: host: mkConnection id host.uplink.interface);
  in {
    nodes =
      physical
      // (networks
        |> filterAttrs (_: network: network.kind == "internet")
        |> mapAttrs (id: network: let
          connections = uplinks id ++ map (link: mkConnection link.node link.interface) network.connections;
        in
          mkInternet {inherit connections;}
          // {
            inherit (network) name;
            interfaces."*" = {
              network = id;
              physicalConnections = connections;
            };
          }));

    networks = mapAttrs (_: network: {inherit (network) name;} // optionalAttrs (network ? cidrv4) {inherit (network) cidrv4;}) networks;
  };
in
  import renderer {
    pkgs = pkgs.extend renderer.overlays.topology;
    modules =
      modules
      ++ [
        networkModule
        {nixosConfigurations = mapAttrs renderHost hosts;}
        {
          networks =
            {
              ${bootstrapNetwork}.name = "WireGuard bootstrap";
            }
            // optionalAttrs placement.transit {
              "${name}-auto-transit".name = "Auto exit transit bridge";
              "${name}-auto-transit-${site.auto.settings.entry}-host".name = "Auto entry host veth";
              "${name}-auto-transit-${site.auto.settings.upstream}-host".name = "Auto upstream host veth";
            };
        }
      ];
  }
