{den, ...}: let
  names = ["cliproxyapi-api-key" "cliproxyapi-management-key"];
in {
  niksos.agenixRules = den.lib.niksos.mkAgenixRules names (with den.hosts.x86_64-linux; [nakama]);

  den.aspects.cli-proxy-api = {
    nixos = {config, ...}: {
      niksos.requiredAgenixSecrets = names;

      services.cliproxyapi = {
        enable = true;
        settings = {
          server = {
            host = "127.0.0.1";
            port = 8317;
          };
          access.api-keys = [{_secret = config.age.secrets.cliproxyapi-api-key.path;}];
          management = {
            allow-remote = false;
            secret-key._secret = config.age.secrets.cliproxyapi-management-key.path;
          };
          observability.logs.logging-to-file = true;
        };
      };
    };
  };
}
