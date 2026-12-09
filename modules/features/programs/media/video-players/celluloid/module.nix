{den, ...}: {
  den.aspects.celluloid = den.lib.niksos.videoPlayer.provider "celluloid" {
    homeManager = {pkgs, ...}: {
      niksos.videoPlayer.providers.celluloid = {
        launchCommand = ["celluloid"];
        desktopId = "io.github.celluloid_player.Celluloid.desktop";
      };

      home.packages = [pkgs.celluloid];
    };
  };
}
