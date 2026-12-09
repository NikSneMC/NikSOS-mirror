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
          {app-id = "dev.zed.*";}
          {app-id = "jetbrains-.*";}
          {app-id = "t3code";}
        ];
        open-on-workspace = workspace 1;
      }
      {
        matches = [
          (appID config.niksos.browser.primary)
          {app-id = "spotify";}
        ];
        open-on-workspace = workspace 2;
      }
      {
        matches =
          (appIDs config.niksos.discordClient.providers)
          ++ [
            {app-id = "com.ayugram.desktop";}
            {app-id = "thunderbird";}
            {app-id = "Element";}
          ];
        open-on-workspace = workspace 4;
        block-out-from = "screen-capture";
      }
      {
        matches = [
          {app-id = "org.prismlauncher.PrismLauncher";}
          {app-id = "com.mojang.*";}
          {app-id = "Minecraft.*";}
          {app-id = "steam.*";}
          {app-id = "factorio";}
          {app-id = "mono";}
          {app-id = "Terraria.bin.*";}
          {app-id = "steam_app_.*";}
        ];
        open-on-workspace = workspace 5;
      }
      {
        matches = [
          {app-id = "com.obsproject.Studio";}
        ];
        open-on-workspace = workspace 6;
      }
      {
        matches = [
          {app-id = "nwg-displays";}
        ];
        open-floating = true;
      }
      {
        matches = [
          {title = "AmneziaVPN";}
          {app-id = "org.pulseaudio.pavucontrol";}
          {app-id = ".blueman-manager-wrapped";}
          {
            app-id = "com.ayugram.desktop";
            title = "Mini App: .*";
          }
        ];
        block-out-from = "screen-capture";
        open-floating = true;
      }
      {
        matches = [
          {app-id = "jetbrains-.*";}
        ];
        open-maximized = true;
      }
      {
        matches = [
          {app-id = "spotify";}
          {app-id = "steam.*";}
          {app-id = "org.gnome.seahorse.*";}
          {app-id = "org.kde.kdeconnect.*";}
        ];
        block-out-from = "screen-capture";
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
