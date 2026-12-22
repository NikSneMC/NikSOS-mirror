{
  den,
  inputs,
  ...
}: {
  den.aspects = {
    zellij-web = {
      includes = with den.aspects; [
        acme
        nginx
        zellij
      ];

      os = {config, ...}: {
        networking.firewall.interfaces.amn0.allowedTCPPorts = [443];

        services.nginx.virtualHosts."zellij.${config.networking.hostName}.niksne.ru" = {
          forceSSL = true;
          enableACME = true;

          locations."/" = {
            proxyPass = "http://127.0.0.1:8082";
            proxyWebsockets = true;
          };
        };
      };

      homeManager = {
        programs.zellij.settings = {
          web_server = true;
          web_sharing = "on";
        };
      };
    };

    zellij = {
      homeManager = args: let
        inherit (builtins) concatStringsSep toJSON;
        plugins = import ./plugins {inherit (inputs) import-tree;} args;
      in {
        imports = [./layouts];

        programs.zellij = {
          enable = true;

          enableFishIntegration = true;
          exitShellOnExit = true;

          settings = {
            default_layout = "custom";

            pane_frame_style = "full";
            mirror_session = true;
            show_startup_tips = false;
            show_release_notes = false;
            ui.pane_frames.rounded_corners = true;
          };

          extraConfig = concatStringsSep "\n" [
            (plugins.config)
            (import ./binds.nix args)
          ];
        };

        xdg.cacheFile = {
          "zellij/permissions.kdl".text = plugins.permissions;
          "zellij/desktop_integration.json".text = toJSON {
            flags = [
              "WizardDismissed"
              "SetupNeverShow"
            ];
          };
        };
      };
    };
  };
}
