let
  backend = {
    config,
    lib,
    ...
  }: let
    inherit (lib) mkOption types mkMerge mkIf mkDefault;

    cfg = config.niksos.netbird.controlPlane;
    component = options:
      mkOption {
        default = null;
        type = types.nullOr (types.submodule {inherit options;});
      };
    text = mkOption {type = types.nonEmptyStr;};
    file = mkOption {type = types.strMatching "/.+";};
    tcpPort = mkOption {type = types.port;};
    turnPortDefault = 3478;
    relayUrl = domain: "rels://${domain}:443";
    optionalText = mkOption {
      type = types.nullOr types.nonEmptyStr;
      default = null;
    };
  in {
    imports = [./oidc.nix];

    options.niksos.netbird.controlPlane = {
      backend = component {
        domain = text;
        issuer = mkOption {type = types.strMatching "https://[^[:space:]]+";};
        gatewayCertificateDirectory = optionalText;
        gatewayAcme = component {
          email = text;
          webroot = file;
        };

        oidc = component {
          clientIdFile = file;
          authorizationEndpoint = text;
          tokenEndpoint = text;
        };

        redirects = mkOption {
          default = {
            login = "/oidc/callback";
            silent = "/oidc/silent-callback";
          };

          type = types.submodule {
            options = {
              login = text;
              silent = text;
            };
          };
        };

        turnPort = mkOption {
          type = types.port;
          default = turnPortDefault;
        };

        relayAddress = optionalText;
        turnSecretFile = file;
        relaySecretFile = file;
        datastoreKeyFile = file;
      };

      relay = component {
        domain = text;
        listen = mkOption {
          type = types.nonEmptyStr;
          default = "127.0.0.1:33080";
        };

        exposedAddress = optionalText;
        secretFile = file;
      };

      turn = component {
        domain = text;
        address = text;
        interface = text;
        port = mkOption {
          type = types.port;
          default = turnPortDefault;
        };

        relayPorts = mkOption {
          type = types.submodule {
            options = {
              from = tcpPort;
              to = tcpPort;
            };
          };
        };

        secretFile = file;
      };
    };

    config = mkMerge [
      (mkIf (cfg.backend != null) (let
        inherit (cfg.backend) domain issuer redirects turnPort turnSecretFile relaySecretFile datastoreKeyFile gatewayAcme;
        relayAddress =
          if cfg.backend.relayAddress != null
          then cfg.backend.relayAddress
          else relayUrl domain;
      in {
        assertions = [
          {
            assertion = gatewayAcme == null || cfg.backend.gatewayCertificateDirectory == null;
            message = "Choose either ACME or supplied TLS for the NetBird backend.";
          }
        ];

        security.acme = mkIf (gatewayAcme != null) {
          acceptTerms = true;
          certs.${domain} = {
            inherit (gatewayAcme) email webroot;
            inherit (config.services.nginx) group;
            reloadServices = ["nginx.service"];
          };
        };

        services = {
          nginx.virtualHosts.${domain}.locations = mkIf config.services.netbird.server.dashboard.enableNginx {
            "= ${redirects.login}".tryFiles = "/index.html =404";
            "= ${redirects.silent}".tryFiles = "/index.html =404";
          };

          netbird.server = {
            inherit domain;
            enable = true;
            enableNginx = mkDefault true;
            dashboard.settings = {
              AUTH_AUTHORITY = issuer;
              AUTH_REDIRECT_URI = redirects.login;
              AUTH_SILENT_REDIRECT_URI = redirects.silent;
            };

            management = {
              oidcConfigEndpoint = "${issuer}/.well-known/openid-configuration";
              settings = {
                DisableDefaultPolicy = true;
                Stuns = [
                  {
                    Proto = "udp";
                    URI = "stun:${domain}:${toString turnPort}";
                  }
                ];

                TURNConfig = {
                  TimeBasedCredentials = true;
                  Secret._secret = turnSecretFile;
                  Turns = [
                    {
                      Proto = "udp";
                      URI = "turn:${domain}:${toString turnPort}";
                    }
                  ];
                };

                Relay = {
                  Addresses = [relayAddress];
                  CredentialsTTL = "24h";
                  Secret._secret = relaySecretFile;
                };

                DataStoreEncryptionKey._secret = datastoreKeyFile;
              };
            };
          };
        };
      }))
      (mkIf (cfg.relay != null) (let
        inherit (cfg.relay) domain listen exposedAddress secretFile;
        relayVhost =
          if (cfg.ingress.relayTlsPort or null) != null
          then lib.defaultTo "${domain}-relay" (cfg.ingress.relayHostname or null)
          else domain;
      in {
        services = {
          netbird.relay = {
            enable = true;
            authSecretFile = secretFile;
            settings = {
              listen-address = listen;
              exposed-address =
                if exposedAddress != null
                then exposedAddress
                else relayUrl domain;
              enable-stun = false;
            };
          };

          nginx.virtualHosts.${relayVhost}.locations."= /relay" = {
            proxyPass = "http://${listen}";
            proxyWebsockets = true;
            recommendedProxySettings = false;
            extraConfig = ''
              proxy_read_timeout 1d;
              proxy_send_timeout 1d;
            '';
          };
        };
      }))
      (mkIf (cfg.turn != null) (let
        inherit (cfg.turn) domain address interface port relayPorts secretFile;
      in {
        services.coturn = {
          enable = true;
          realm = domain;
          listening-port = port;
          listening-ips = [address];
          relay-ips = [address];
          min-port = relayPorts.from;
          max-port = relayPorts.to;
          use-auth-secret = true;
          static-auth-secret-file = secretFile;
          no-tls = true;
          no-dtls = true;
          no-cli = true;
          extraConfig = ''
            no-tcp
            no-tcp-relay
            no-multicast-peers
            denied-peer-ip=10.0.0.0-10.255.255.255
            denied-peer-ip=127.0.0.0-127.255.255.255
            denied-peer-ip=169.254.0.0-169.254.255.255
            denied-peer-ip=172.16.0.0-172.31.255.255
            denied-peer-ip=192.168.0.0-192.168.255.255
          '';
        };

        networking.firewall.interfaces.${interface} = {
          allowedUDPPorts = [port];
          allowedUDPPortRanges = [relayPorts];
        };
      }))
    ];
  };
in {
  den.aspects.netbird-control-plane = {
    os = {
      imports = [backend ./ingress.nix ./native.nix (import ./container.nix {inherit backend;})];
    };
  };
}
