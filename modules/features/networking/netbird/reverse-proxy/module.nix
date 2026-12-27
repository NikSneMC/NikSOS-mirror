{
  den.aspects.netbird-reverse-proxy = {
    os = {
      config,
      lib,
      pkgs,
      ...
    }: let
      inherit (lib) mkIf mkOption types;

      cfg = config.niksos.netbird.reverseProxy;
      text = mkOption {type = types.nonEmptyStr;};
    in {
      options.niksos.netbird.reverseProxy = mkOption {
        default = null;
        type = types.nullOr (types.submodule {
          options = {
            domain = text;
            managementUrl = text;
            environmentFile = text;
            privateServices = mkOption {
              type = types.bool;
              default = false;
              description = "Enable NetBird-only services over per-account WireGuard listeners.";
            };
            port = mkOption {type = types.port;};
          };
        });
      };

      config = mkIf (cfg != null) {
        systemd.services.netbird-proxy = {
          description = "NetBird reverse proxy";
          wantedBy = ["multi-user.target"];
          wants = ["network-online.target"];
          after = ["network-online.target"];
          environment = {
            NB_PROXY_DOMAIN = cfg.domain;
            NB_PROXY_MANAGEMENT_ADDRESS = cfg.managementUrl;
            NB_PROXY_ADDRESS = "127.0.0.1:${toString cfg.port}";
            NB_PROXY_HEALTH_ADDRESS = "127.0.0.1:9088";
            NB_PROXY_CERTIFICATE_DIRECTORY = "/var/lib/netbird-proxy/certs";
            NB_PROXY_ACME_CERTIFICATES = "true";
            NB_PROXY_ACME_CHALLENGE_TYPE = "tls-alpn-01";
            NB_PROXY_PRIVATE = lib.boolToString cfg.privateServices;
            NB_PROXY_SUPPORTS_CUSTOM_PORTS = "false";
          };

          serviceConfig = {
            DynamicUser = true;
            StateDirectory = "netbird-proxy";
            WorkingDirectory = "/var/lib/netbird-proxy";
            EnvironmentFile = cfg.environmentFile;
            ExecStart = lib.getExe pkgs.netbird-proxy;
            Restart = "on-failure";
            RestartSec = "5s";
          };
        };
      };
    };
  };
}
