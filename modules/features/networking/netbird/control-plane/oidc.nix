{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkForce;

  backend = config.niksos.netbird.controlPlane.backend;
  cfg =
    if backend == null
    then null
    else backend.oidc;
  inherit (cfg) clientIdFile;
  runtimeDirectory = "netbird-oidc";
  runtime = "/run/${runtimeDirectory}";
  gateway = backend.domain;
  issuer = backend.issuer;
  dashboard = config.services.netbird.server.dashboard.finalDrv;
  id = {_secret = clientIdFile;};
in {
  config = mkIf (cfg != null && issuer != null) {
    services = {
      nginx.virtualHosts.${gateway}.root = mkForce "${runtime}/dashboard";
      netbird.server = {
        dashboard.settings = {
          AUTH_CLIENT_ID = "NETBIRD_RUNTIME_OIDC_CLIENT_ID";
          AUTH_AUDIENCE = "NETBIRD_RUNTIME_OIDC_CLIENT_ID";
        };

        management.settings = {
          HttpConfig = {
            AuthAudience = id;
            AuthIssuer = issuer;
            AuthUserIDClaim = "sub";
          };

          PKCEAuthorizationFlow.ProviderConfig = {
            Audience = id;
            ClientID = id;
            AuthorizationEndpoint = cfg.authorizationEndpoint;
            TokenEndpoint = cfg.tokenEndpoint;
            UseIDToken = true;
          };
        };
      };
    };

    systemd = {
      services = {
        netbird-management = {
          requires = ["netbird-oidc-dashboard.service"];
          wants = ["network-online.target"];
          after = ["network-online.target" "netbird-oidc-dashboard.service"];
          unitConfig.ConditionFileNotEmpty = clientIdFile;
        };

        netbird-oidc-dashboard = {
          unitConfig.ConditionFileNotEmpty = clientIdFile;
          path = with pkgs; [coreutils findutils gnugrep gnused];
          serviceConfig = {
            Type = "oneshot";
            RuntimeDirectory = runtimeDirectory;
            RemainAfterExit = true;
          };

          script = ''
            client=$(<${clientIdFile})
            [[ "$client" =~ ^[a-zA-Z0-9._~:@+-]+$ ]]
            mkdir -p ${runtime}/dashboard
            cp -r --no-preserve=mode ${dashboard}/. ${runtime}/dashboard/
            grep -rlZ NETBIRD_RUNTIME_OIDC_CLIENT_ID ${runtime}/dashboard |
              xargs -0r sed -i "s/NETBIRD_RUNTIME_OIDC_CLIENT_ID/$client/g"
          '';
        };
      };
    };
  };
}
