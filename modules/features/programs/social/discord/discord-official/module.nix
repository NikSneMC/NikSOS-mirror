{den, ...}: {
  den.aspects.discord = den.lib.niksos.discordClient.provider "discord" {
    homeManager = {
      imports = [../plugins/vencord.nix];

      niksos.discordClient.providers.discord = {
        launchCommand = ["discord"];
        appId = "discord";
        uriDesktopId = "discord.desktop";
      };

      programs.nixcord.discord = {
        enable = true;
        vencord.enable = true;
      };
    };
  };
}
