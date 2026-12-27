{den, ...}: let
  capability = den.lib.niksos.mkMimeCapability {
    name = "archiveHandler";
    baseAspect = "archive-handler";
    mimeTypes = [
      "application/gzip"
      "application/vnd.rar"
      "application/x-7z-compressed"
      "application/x-bzip2"
      "application/x-bzip2-compressed-tar"
      "application/x-compressed-tar"
      "application/x-tar"
      "application/x-xz"
      "application/x-xz-compressed-tar"
      "application/x-zstd-compressed-tar"
      "application/zip"
      "application/zstd"
    ];
  };
in {
  den = {
    lib.niksos.archiveHandler = capability;

    aspects.archive-handler = {
      inherit (capability) homeManager xdgApps;
    };
  };
}
