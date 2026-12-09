{
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption;
  inherit (lib.types) nonEmptyStr;
  inherit (den.lib.niksos) mkMimeDefaults mkProgramCapability;
in {
  den = {
    lib.niksos.pdfViewer = mkProgramCapability {
      name = "pdfViewer";
      baseAspect = "pdf-viewer";
      roles = ["primary" "secondary"];
      metadata.desktopId = mkOption {
        type = nonEmptyStr;
        description = "Desktop entry ID for opening PDF documents.";
      };
    };

    aspects.pdf-viewer.homeManager = {config, ...}: {
      options = den.lib.niksos.pdfViewer.options config;

      config.xdg.mimeApps = {
        enable = true;
        defaultApplications = config.niksos.pdfViewer |> mkMimeDefaults ["application/pdf"];
      };
    };
  };
}
