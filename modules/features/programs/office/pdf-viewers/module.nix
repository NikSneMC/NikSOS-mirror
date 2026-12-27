{den, ...}: let
  capability = den.lib.niksos.mkMimeCapability {
    name = "pdfViewer";
    baseAspect = "pdf-viewer";
    mimeTypes = ["application/pdf"];
  };
in {
  den = {
    lib.niksos.pdfViewer = capability;

    aspects.pdf-viewer = {
      inherit (capability) homeManager xdgApps;
    };
  };
}
