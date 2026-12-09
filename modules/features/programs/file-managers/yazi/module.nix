{den, ...}: {
  den.aspects.yazi = den.lib.niksos.fileManager.provider "yazi" {
    homeManager = {
      niksos.fileManager.providers.yazi = {
        launchCommand = ["xdg-terminal-exec" "--" "yazi"];
        desktopId = "yazi.desktop";
      };

      xdg.terminal-exec.enable = true;

      programs.yazi = {
        enable = true;
        shellWrapperName = "y";
      };
    };
  };
}
