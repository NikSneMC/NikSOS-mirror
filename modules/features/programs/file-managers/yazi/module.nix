{den, ...}: {
  den.aspects.yazi = den.lib.niksos.fileManager.provider "yazi" {
    provides.asPrimary.includes = [den.aspects.terminal-emulator];

    homeManager = {
      niksos.fileManager.providers.yazi = {
        launchCommand = ["xdg-terminal-exec" "--" "yazi"];
        desktopId = "yazi.desktop";
      };

      programs.yazi = {
        enable = true;
        shellWrapperName = "y";
      };
    };
  };
}
