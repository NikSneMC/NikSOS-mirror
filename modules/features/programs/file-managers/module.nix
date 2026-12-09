{den, ...}: let
  capability = den.lib.niksos.mkMimeCapability {
    name = "fileManager";
    baseAspect = "file-manager";
    mimeTypes = ["inode/directory"];
  };
in {
  den.lib.niksos.fileManager = capability;
  den.aspects.file-manager.homeManager = capability.homeManager;
}
