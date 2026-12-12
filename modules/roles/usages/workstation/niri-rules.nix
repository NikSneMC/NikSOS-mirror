{
  config,
  lib,
  options,
  ...
}: let
  inherit (lib) escapeRegex mkAfter mapAttrsToList mkIf;
  workspace = id: config.programs.niri.settings.workspaces.${toString id}.name;
in {
  config = mkIf (options ? programs.niri.settings) {
    programs.niri.settings.window-rules = mkAfter [
      {
        matches = [
          {app-id = "dev.zed.*";}
          {app-id = "jetbrains-.*";}
          {app-id = "t3code";}
        ];
        open-on-workspace = workspace 1;
      }
      {
        matches =
          (
            (config.niksos.discordClient.providers or {})
            |> mapAttrsToList (_: {appId, ...}: {app-id = "(?i)^${escapeRegex appId}$";})
          )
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
          {app-id = "steam.*";}
        ];
        open-on-workspace = workspace 5;
      }
      {
        matches = [
          {app-id = "com.mojang.*";}
          {app-id = "Minecraft.*";}
          {app-id = "factorio";}
          {app-id = "mono";}
          {app-id = "Terraria.bin.*";}
          {app-id = "steam_app_.*";}
        ];
        open-on-workspace = workspace 5;
        open-fullscreen = true;
      }
      {
        matches = [
          {app-id = "com.obsproject.Studio";}
        ];
        open-on-workspace = workspace 6;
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
        matches = [{app-id = "spotify";}];
        open-on-workspace = workspace 2;
      }
      {
        matches = [
          {title = "AmneziaVPN";}
          {
            app-id = "com.ayugram.desktop";
            title = "Mini App: .*";
          }
        ];
        block-out-from = "screen-capture";
        open-floating = true;
      }
    ];
  };
}
