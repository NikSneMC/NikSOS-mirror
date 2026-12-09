{den, ...}: {
  den.aspects.discord-phoenix = den.lib.niksos.discordClient.provider "discord-phoenix" {
    homeManager = {
      niksos.discordClient.providers.discord-phoenix = {
        launchCommand = ["discord-phoenix"];
        appId = "com.discord.libdiscord";
        desktopId = "com.discord.libdiscord.desktop";
      };

      programs.nixcord.discord.phoenix = {
        enable = true;
        sunbird.enable = false;
      };
    };
  };
}
