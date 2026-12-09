{den, ...}: {
  den.aspects.gtk-file-chooser = den.lib.niksos.fileChooserPortal.provider "gtk-file-chooser" {
    homeManager = {pkgs, ...}: {
      niksos.fileChooserPortal.providers.gtk-file-chooser = {
        portalId = "gtk";
        package = pkgs.xdg-desktop-portal-gtk;
      };
    };
  };
}
