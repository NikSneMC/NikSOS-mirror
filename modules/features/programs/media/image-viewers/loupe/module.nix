{den, ...}: {
  den.aspects.loupe = den.lib.niksos.imageViewer.provider "loupe" {
    homeManager = {pkgs, ...}: {
      niksos.imageViewer.providers.loupe = {
        launchCommand = ["loupe"];
        desktopId = "org.gnome.Loupe.desktop";
      };

      home.packages = [pkgs.loupe];
    };
  };
}
