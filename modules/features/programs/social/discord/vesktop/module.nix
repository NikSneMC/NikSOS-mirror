{den, ...}: {
  den.aspects.vesktop = den.lib.niksos.discordClient.provider "vesktop" {
    homeManager = {
      imports = [../plugins/vencord.nix];

      niksos.discordClient.providers.vesktop = {
        launchCommand = ["vesktop"];
        appId = "vesktop";
        uriDesktopId = "vesktop.desktop";
      };

      programs.nixcord.vesktop.enable = true;
    };
  };
}
