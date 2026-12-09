{den, ...}: {
  den.aspects.file-roller = den.lib.niksos.archiveHandler.provider "file-roller" {
    homeManager = {pkgs, ...}: {
      niksos.archiveHandler.providers.file-roller = {
        launchCommand = ["file-roller"];
        desktopId = "org.gnome.FileRoller.desktop";
      };

      home.packages = [pkgs.file-roller];
    };
  };
}
