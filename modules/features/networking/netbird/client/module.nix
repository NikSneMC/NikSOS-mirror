{
  den,
  lib,
  ...
}: let
  inherit (lib) mkDefault;
  inherit (den.lib.niksos) mkScratchpadBind argv;
in {
  den.aspects.netbird-client = {
    provides.ui = {
      includes = with den.aspects; [netbird-client];

      desktop = {
        window_rules = [
          {
            matches = [{appId = "org.wails.netbird";}];
            floating = true;
            private = true;
          }
        ];

        binds = {
          "Mod+Ctrl+N" =
            mkScratchpadBind {
              field = "appId";
              value = "org.wails.netbird";
            } {
              description = "Toggle infra access software";
              command = argv "netbird-ui";
            };
        };
      };

      os = {
        services.netbird.ui.enable = true;
      };
    };

    os = {
      services.netbird = {
        ui.enable = mkDefault false;
        clients.netbird = {
          interface = mkDefault "netbird0";
          port = mkDefault 51821;
          openFirewall = mkDefault false;
          openInternalFirewall = mkDefault false;
        };
      };
    };
  };
}
