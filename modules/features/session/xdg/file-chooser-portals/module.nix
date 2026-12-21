{
  den,
  lib,
  ...
}: let
  inherit (lib) mkIf mkOption unique;
  inherit (lib.types) nonEmptyStr package;
  inherit (den.lib.niksos) mkProgramCapability rankedProviders;
in {
  den = {
    lib.niksos.fileChooserPortal = mkProgramCapability {
      name = "fileChooserPortal";
      baseAspect = "file-chooser-portal";
      launchable = false;
      roles = ["primary" "secondary"];
      metadata = {
        portalId = mkOption {
          type = nonEmptyStr;
          description = "Backend ID used in portals.conf for the FileChooser interface.";
        };
        package = mkOption {
          type = package;
          description = "Package that provides the file chooser portal backend.";
        };
      };
    };

    aspects.file-chooser-portal = {
      homeManager = {config, ...}: let
        ranked = rankedProviders config.niksos.fileChooserPortal;
      in {
        options = den.lib.niksos.fileChooserPortal.options config;

        config.xdg.portal = mkIf (ranked != []) {
          enable = true;
          extraPortals = ranked |> map (provider: provider.package) |> unique;
          config.common."org.freedesktop.impl.portal.FileChooser" = ranked |> map (provider: provider.portalId) |> unique;
        };
      };
    };
  };
}
