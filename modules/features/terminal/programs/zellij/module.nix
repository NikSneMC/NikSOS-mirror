{inputs, ...}: {
  den.aspects = {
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
