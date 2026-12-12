{
  config,
  lib,
  ...
}: let
  inherit (lib) mapAttrsToList escapeRegex;

  inherit (config.theme) colors;

  workspace = id: config.programs.niri.settings.workspaces.${toString id}.name;
  appID = {appId, ...}: {
    app-id = "(?i)^${escapeRegex appId}$";
  };
  appIDs = mapAttrsToList (_: appID);
in {
  programs.niri.settings = {
    window-rules = [
      {
        geometry-corner-radius = let
          radius = 12.;
        in {
          bottom-left = radius;
          bottom-right = radius;
          top-left = radius;
          top-right = radius;
        };
        clip-to-geometry = true;
        open-maximized = true;
        on-xdg-activate = "set-urgent";
      }
      {
        matches = [
          {is-focused = true;}
        ];
        opacity = 0.99;
      }
      {
        matches = [
          {is-focused = false;}
        ];
        opacity = 0.95;
      }
      {
        matches = [
          {is-window-cast-target = true;}
        ];
        border = {
          active.color = "#${colors.red}";
          inactive.color = "#${colors.maroon}";
          urgent.color = "#${colors.peach}";
        };
        tab-indicator = {
          active.color = "#${colors.red}";
          inactive.color = "#${colors.maroon}";
          urgent.color = "#${colors.peach}";
        };
      }
      {
        matches = [
          (appID config.niksos.browser.primary)
        ];
        open-on-workspace = workspace 2;
      }
      {
        matches = [
          {app-id = "nwg-displays";}
        ];
        open-floating = true;
      }
      {
        matches = [
          {app-id = "org.pulseaudio.pavucontrol";}
          {app-id = ".blueman-manager-wrapped";}
        ];
        block-out-from = "screen-capture";
        open-floating = true;
      }
      {
        matches = appIDs config.niksos.terminalEmulator.providers;
        background-effect.blur = true;
      }
    ];

    layer-rules = [
      {
        matches = [{namespace = "^noctalia-backdrop";}];
        place-within-backdrop = true;
      }
      {
        matches = [
          {namespace = "noctalia-notification";}
          {namespace = "noctalia-panel";}
        ];
        block-out-from = "screen-capture";
      }
    ];
  };
}
