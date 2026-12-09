{den, ...}: {
  den.aspects.amberol = den.lib.niksos.audioPlayer.provider "amberol" {
    homeManager = {pkgs, ...}: {
      niksos.audioPlayer.providers.amberol = {
        launchCommand = ["amberol"];
        desktopId = "io.bassi.Amberol.desktop";
      };

      home.packages = [pkgs.amberol];
    };
  };
}
