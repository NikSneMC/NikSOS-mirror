{
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption;
  inherit (lib.types) nonEmptyStr;
  inherit (den.lib.niksos) mkProgramCapability;
in {
  den = {
    lib.niksos.fileManager = mkProgramCapability {
      name = "fileManager";
      baseAspect = "file-manager";
      metadata = {
        desktopId = mkOption {
          type = nonEmptyStr;
          description = "Desktop entry ID for opening directories, including the .desktop suffix.";
        };
      };
    };

    aspects.file-manager = {
      homeManager = {config, ...}: {
        options = den.lib.niksos.fileManager.options config;

        config.xdg.mimeApps.defaultApplications."inode/directory" = [config.niksos.fileManager.primary.desktopId];
      };
    };
  };
}
