{den, ...}: {
  den.aspects.equibop = den.lib.niksos.discordClient.provider "equibop" {
    provides.asPrimary.homeManager.programs.nixcord.equibop.settings.arRPC = true;

    homeManager = {
      config,
      lib,
      ...
    }: let
      inherit (lib) mkDefault;
      inherit (config.theme) colors;
    in {
      imports = [../plugins];

      niksos.discordClient.providers.equibop = {
        launchCommand = ["equibop"];
        appId = "equibop";
      };

      home.file."${config.xdg.configHome}/equibop/settings.json".force = true;

      programs.nixcord.equibop = {
        enable = true;
        settings = {
          tray = true;
          minimizeToTray = true;
          arRPC = mkDefault false;
          staticTitle = true;
          trayMainOverride = false;
          splashColor = "#${colors.text}";
          splashBackground = "#${colors.base}";
          trayColorType = "custom";
          trayAutoFill = "auto";
          disableMinSize = true;
          splashAnimationPath = "/var/lib/AccountsService/icons/${config.home.username}";
        };
      };
    };
  };
}
