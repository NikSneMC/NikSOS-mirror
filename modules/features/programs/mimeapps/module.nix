{
  den,
  lib,
  ...
}: let
  inherit (builtins) elem filter;
  inherit (lib) filterAttrs genAttrs mkOption unique;
  inherit (lib.types) listOf nonEmptyStr;
  inherit (den.lib.niksos) mkMimeDefaults mkProgramCapability rankedProviders;
in {
  den.lib.niksos.mkMimeDefaults = mimeTypes: capability: let
    ranked = rankedProviders capability;
  in
    genAttrs mimeTypes (mimeType:
      ranked
      |> filter (provider: (provider.desktopId or null) != null && elem mimeType (provider.mimeTypes or mimeTypes))
      |> map (provider: provider.desktopId)
      |> unique)
    |> filterAttrs (_: desktopIds: desktopIds != []);

  den.lib.niksos.mkMimeCapability = {
    name,
    baseAspect,
    mimeTypes,
  }: let
    capability = mkProgramCapability {
      inherit name baseAspect;
      roles = ["primary" "secondary"];
      metadata = {
        desktopId = mkOption {
          type = nonEmptyStr;
          description = "Desktop entry ID for the MIME handler.";
        };
        mimeTypes = mkOption {
          type = listOf nonEmptyStr;
          default = mimeTypes;
          description = "MIME types this provider handles for this purpose.";
        };
      };
    };
  in
    capability
    // {
      homeManager = {config, ...}: {
        options = capability.options config;

        config.xdg.mimeApps = {
          enable = true;
          defaultApplications = config.niksos.${name} |> mkMimeDefaults mimeTypes;
        };
      };
    };

  den.aspects.mimeapps = {
    homeManager = {
      xdg.configFile."mimeapps.list".force = true;
    };
  };
}
