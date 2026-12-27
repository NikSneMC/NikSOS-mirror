{den, ...}: let
  capability = den.lib.niksos.mkMimeCapability {
    name = "fileManager";
    baseAspect = "file-manager";
    mimeTypes = ["inode/directory"];
  };
in {
  den = {
    lib.niksos.fileManager = capability;

    aspects.file-manager = {
      inherit (capability) homeManager xdgApps;

      desktop = {
        binds = {
          "Mod+E" = {
            description = "Launch file manager";
            command.capability = "fileManager";
          };
        };
      };
    };
  };
}
