{
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption;
  inherit (lib.types) nonEmptyStr nullOr;
  inherit (den.lib.niksos) mkProgramCapability;
in {
  den = {
    lib.niksos.editor = mkProgramCapability {
      name = "editor";
      baseAspect = "editor";
      metadata = {
        desktopId = mkOption {
          type = nullOr nonEmptyStr;
          default = null;
          description = "Desktop entry ID for the plain-text association, including the .desktop suffix.";
        };
      };
    };

    aspects.editor = {
      homeManager = {
        config,
        lib,
        ...
      }: let
        inherit (lib) optionalAttrs;
        inherit (config.niksos.editor.primary) escapedLaunchCommand desktopId;
      in {
        options = den.lib.niksos.editor.options config;

        config = {
          home.sessionVariables = {
            EDITOR = escapedLaunchCommand;
            VISUAL = escapedLaunchCommand;
          };
          xdg.mimeApps.defaultApplications = optionalAttrs (desktopId != null) {
            "text/plain" = [desktopId];
          };
        };
      };
    };
  };
}
