{den, ...}: {
  den.aspects.thunar = den.lib.niksos.fileManager.provider "thunar" {
    homeManager = {pkgs, ...}: {
      niksos.fileManager.providers.thunar = {
        launchCommand = ["thunar"];
        desktopId = "thunar.desktop";
      };

      home.packages = with pkgs; [
        (thunar.override {
          thunarPlugins = with xfce; [
            thunar-archive-plugin
            thunar-volman
            thunar-media-tags-plugin
          ];
        })
      ];
    };
  };
}
