{
  den,
  lib,
  ...
}: let
  inherit (lib) head mkOption optionalAttrs;
  inherit (lib.types) nonEmptyStr nullOr;
  inherit (den.lib.niksos) mkMimeDefaults mkProgramCapability rankedProviders;
in {
  den = {
    lib.niksos.editor = mkProgramCapability {
      name = "editor";
      baseAspect = "editor";
      roles = ["primary" "secondary"];
      metadata = {
        desktopId = mkOption {
          type = nullOr nonEmptyStr;
          default = null;
          description = "Desktop entry ID for the plain-text association, including the .desktop suffix.";
        };
      };
    };

    aspects.editor = {
      homeManager = {config, ...}: let
        inherit (config.niksos) editor;
        ranked = rankedProviders editor;
      in {
        options = den.lib.niksos.editor.options config;

        config = {
          home.sessionVariables = optionalAttrs (ranked != []) {
            EDITOR = (head ranked).escapedLaunchCommand;
            VISUAL = (head ranked).escapedLaunchCommand;
          };
          xdg.mimeApps = {
            enable = true;
            defaultApplications = editor |> mkMimeDefaults ["text/plain"];
          };
        };
      };
    };
  };
}
