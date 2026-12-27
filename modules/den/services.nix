{
  den,
  lib,
  ...
}: let
  inherit (builtins) filter length map;
  inherit (lib) assertMsg concatMapStringsSep mkOption types unique toLower;
  inherit (den.lib.niksos) mkCapability;

  address = mkOption {type = types.strMatching "[a-zA-Z0-9.-]+";};
  port = mkOption {type = types.port;};
  listener = mkOption {type = types.strMatching "[a-zA-Z0-9_]+";};
  endpoint = types.submodule {options = {inherit address port;};};
in {
  den = {
    attributes = {
      certificateRequests = {
        description = "Server certificate consumers and service reload requirements";
        type = types.submodule {
          options = {
            domain = address;
            service = mkOption {type = types.strMatching "[a-zA-Z0-9._@-]+";};
          };
        };
      };

      ingressRequests = {
        description = "SNI names and TCP endpoints offered to a named TLS passthrough listener";
        type = types.submodule {
          options = {
            inherit listener;
            domain = address;
            target = mkOption {type = endpoint;};
          };
        };
      };
    };

    lib.niksos = {
      acmeCertificate = mkCapability {
        name = "acme-certificate";

        options = {
          domain = address;
          challenge = mkOption {
            type = types.nullOr (types.submodule {
              options = {
                email = mkOption {type = types.nonEmptyStr;};
                webroot = mkOption {type = types.path;};
              };
            });

            default = null;
          };
        };

        aspect = {
          domain,
          challenge,
        }: {
          nixos = {certificateRequests, ...}: let
            requests = filter (request: request.domain == domain) certificateRequests;
            unit = "acme-${domain}.service";
          in
            assert assertMsg (requests != []) "No consumer for certificate ${domain}"; {
              imports = [
                ({config, ...}: {
                  options.niksos.certificateDirectories = mkOption {type = types.attrsOf types.str;};

                  config = {
                    niksos.certificateDirectories.${domain} = config.security.acme.certs.${domain}.directory;
                    security.acme = {
                      acceptTerms = lib.mkIf (challenge != null) true;
                      certs.${domain} =
                        (
                          if challenge == null
                          then {}
                          else challenge
                        )
                        // {
                          reloadServices = map (request: "${request.service}.service") requests;
                        };
                    };

                    systemd.services = lib.genAttrs (map (request: request.service) requests) (_: {
                      after = [unit];
                      requires = [unit];
                      serviceConfig.SupplementaryGroups = [config.security.acme.certs.${domain}.group];
                    });
                  };
                })
              ];
            };
        };
      };

      tlsPassthrough = mkCapability {
        name = "tls-passthrough";

        options = {
          inherit listener address port;
          interface = mkOption {type = types.nonEmptyStr;};
        };

        aspect = {
          listener,
          address,
          port,
          interface,
        }: {
          nixos = {ingressRequests, ...}: let
            routes = filter (request: request.listener == listener) ingressRequests;
            names = map (request: toLower request.domain) routes;
            upstream = request: "${request.domain} ${request.target.address}:${toString request.target.port};";
            variable = "$" + listener;
          in
            assert assertMsg (routes != [] && length names == length (unique names)) "TLS listener ${listener} requires unique routes"; {
              services.nginx.streamConfig = ''
                map $ssl_preread_server_name ${variable} {
                  hostnames;
                  ${concatMapStringsSep "\n  " upstream routes}
                  default 127.0.0.1:1;
                }
                server {
                  listen ${address}:${toString port};
                  ssl_preread on;
                  proxy_pass ${variable};
                  proxy_connect_timeout 10s;
                  proxy_timeout 1d;
                }
              '';
              networking.firewall.interfaces.${interface}.allowedTCPPorts = [port];
            };
        };
      };
    };
  };
}
