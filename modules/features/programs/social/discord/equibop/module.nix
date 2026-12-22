{
  den,
  inputs,
  ...
}: {
  den.aspects.equibop = den.lib.niksos.discordClient.provider "equibop" {
    homeManager = {
      config,
      lib,
      ...
    }: let
      inherit (lib) mkDefault;
      inherit (config.theme) colors;
    in {
      imports = [(import ../plugins {inherit (inputs) import-tree;})];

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
          arRPC = mkDefault (config.niksos.discordClient.providers.equibop.priority == 1);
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
