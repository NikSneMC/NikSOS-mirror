{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkOption types mkIf genAttrs optionalAttrs;
  cfg = config.niksos.netbird.controlPlane.ingress;
  text = mkOption {type = types.nonEmptyStr;};
in {
  options.niksos.netbird.controlPlane.ingress = mkOption {
    default = null;
    type = types.nullOr (types.submodule {
      options = {
        gateway = text;
        address = text;
        backend = text;
        routes = mkOption {
          default = {};
          type = types.attrsOf (types.submodule {
            options = {
              upstream = text;
              challengeHost = mkOption {
                type = types.nullOr types.nonEmptyStr;
                default = null;
              };
            };
          });
        };
        blindForward = mkOption {
          default = null;
          type = types.nullOr (types.submodule {
            options = {
              httpPort = mkOption {type = types.port;};
              httpsPort = mkOption {type = types.port;};
            };
          });
        };
        relayTlsPort = mkOption {
          type = types.nullOr types.port;
          default = null;
        };
        relayHostname = mkOption {
          type = types.nullOr types.nonEmptyStr;
          default = null;
        };
        interface = text;
        acmeEmail = text;
        upstreamTrustFile = mkOption {
          type = types.strMatching "/.+";
          default = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
        };
        certificates = mkOption {
          default = null;
          type = types.nullOr (types.attrsOf (types.submodule {
            options = {
              certificateFile = text;
              privateKeyFile = text;
            };
          }));
        };
      };
    });
  };
  config = mkIf (cfg != null) (let
    inherit (cfg) address backend;
    domains = [cfg.gateway] ++ builtins.attrNames cfg.routes;
    upstreamTls = domain: ''
      proxy_ssl_server_name on;
      proxy_ssl_name ${domain};
      proxy_ssl_verify on;
      proxy_ssl_verify_depth 2;
      proxy_ssl_trusted_certificate ${cfg.upstreamTrustFile};
    '';
    grpcLocation = domain: upstream: {
      extraConfig = ''
        grpc_pass grpcs://${upstream};
        grpc_set_header Host ${domain};
        grpc_set_header X-Forwarded-For $remote_addr;
        grpc_ssl_server_name on;
        grpc_ssl_name ${domain};
        grpc_ssl_verify on;
        grpc_ssl_verify_depth 2;
        grpc_ssl_trusted_certificate ${cfg.upstreamTrustFile};
        grpc_read_timeout 1d;
        grpc_send_timeout 1d;
        grpc_socket_keepalive on;
      '';
    };
  in {
    security.acme = mkIf (cfg.certificates == null && cfg.blindForward == null) {
      acceptTerms = true;
      certs = genAttrs domains (_: {email = cfg.acmeEmail;});
    };

    services.nginx = {
      enable = true;
      recommendedTlsSettings = true;
      streamConfig =
        if cfg.blindForward != null
        then ''
          server {
            listen ${address}:80;
            proxy_pass ${backend}:${toString cfg.blindForward.httpPort};
            proxy_connect_timeout 10s;
          }
          server {
            listen ${address}:443;
            proxy_pass ${backend}:${toString cfg.blindForward.httpsPort};
            proxy_connect_timeout 10s;
            proxy_timeout 1d;
          }
        ''
        else
          lib.optionalString (cfg.relayTlsPort != null) ''
            map $ssl_preread_server_name $netbird_tls_upstream {
              ${cfg.gateway} ${backend}:443;
              ${lib.concatStringsSep "\n  " (lib.mapAttrsToList (domain: route: "${domain} ${route.upstream};") cfg.routes)}
              default 127.0.0.1:1;
            }
            server {
              listen ${address}:443;
              ssl_preread on;
              proxy_pass $netbird_tls_upstream;
              proxy_connect_timeout 10s;
              proxy_timeout 1d;
            }
          '';
      virtualHosts =
        optionalAttrs (cfg.blindForward == null) (genAttrs domains (domain: let
          isGateway = domain == cfg.gateway;
          upstream =
            if isGateway
            then "${backend}:443"
            else cfg.routes.${domain}.upstream;
        in
          {
            listenAddresses = [address];
            enableACME = cfg.certificates == null;
            acmeFallbackHost =
              if cfg.certificates != null
              then null
              else if isGateway
              then "${backend}:8080"
              else cfg.routes.${domain}.challengeHost;
            forceSSL = cfg.relayTlsPort == null;
          }
          // optionalAttrs (cfg.relayTlsPort != null) {
            listen = [
              {
                addr = address;
                port = 80;
              }
            ];
            locations."/".return = "404";
          }
          // optionalAttrs (cfg.relayTlsPort == null) {
            locations =
              {
                "/" = {
                  proxyPass = "https://${upstream}";
                  recommendedProxySettings = false;
                  extraConfig = ''
                    proxy_set_header Host ${domain};
                    proxy_set_header X-Forwarded-Proto https;
                    proxy_set_header X-Forwarded-For $remote_addr;
                    ${upstreamTls domain}
                    ${lib.optionalString (!isGateway) ''
                      error_page 418 = @upstream-grpc;
                      if ($content_type ~ "^application/grpc([+;]|$)") { return 418; }
                    ''}
                  '';
                };
              }
              // optionalAttrs isGateway (genAttrs ["/management.ManagementService/" "/signalexchange.SignalExchange/"] (_: grpcLocation domain upstream))
              // optionalAttrs (!isGateway) {"@upstream-grpc" = grpcLocation domain upstream;};
          }
          // optionalAttrs (cfg.certificates != null) {
            sslCertificate = cfg.certificates.${domain}.certificateFile;
            sslCertificateKey = cfg.certificates.${domain}.privateKeyFile;
          }))
        // optionalAttrs (cfg.relayTlsPort != null && cfg.relayHostname == null) {
          "${cfg.gateway}-relay" =
            {
              serverName = cfg.gateway;
              onlySSL = true;
              listen = [
                {
                  addr = address;
                  port = cfg.relayTlsPort;
                  ssl = true;
                }
              ];
              locations."/".return = "404";
            }
            // (
              if cfg.certificates == null
              then {useACMEHost = cfg.gateway;}
              else {
                sslCertificate = cfg.certificates.${cfg.gateway}.certificateFile;
                sslCertificateKey = cfg.certificates.${cfg.gateway}.privateKeyFile;
              }
            );
        }
        // optionalAttrs (cfg.relayTlsPort != null && cfg.relayHostname != null) {
          ${cfg.relayHostname} = {
            onlySSL = true;
            http2 = false;
            listen = [
              {
                addr = address;
                port = cfg.relayTlsPort;
                ssl = true;
              }
            ];
            useACMEHost = cfg.relayHostname;
            locations."/".return = "404";
          };
        };
    };

    networking.firewall.interfaces.${cfg.interface}.allowedTCPPorts = [80 443] ++ lib.optional (cfg.relayTlsPort != null) cfg.relayTlsPort;
  });
}
