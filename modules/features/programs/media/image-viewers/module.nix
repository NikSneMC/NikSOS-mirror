{den, ...}: let
  capability = den.lib.niksos.mkMimeCapability {
    name = "imageViewer";
    baseAspect = "image-viewer";
    mimeTypes = [
      "image/gif"
      "image/jpeg"
      "image/png"
      "image/svg+xml"
    ];
  };
in {
  den = {
    lib.niksos.imageViewer = capability;

    aspects.image-viewer = {
      inherit (capability) homeManager xdgApps;
    };
  };
}
