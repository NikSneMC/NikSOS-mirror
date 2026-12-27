{
  den,
  lib,
  ...
}: let
  inherit (builtins) elem filter;
  inherit (builtins) attrValues concatLists mapAttrs;
  inherit (lib) filterAttrs genAttrs mkIf mkOption unique zipAttrsWith;
  inherit (lib.types) attrsOf listOf nonEmptyStr submodule;
  inherit (den.lib.niksos) mkMimeDefaults mkProgramCapability rankedProviders;

  route = den.lib.policy.route {
    fromClass = "xdgApps";
    intoClass = "homeManager";
    path = ["niksos" "xdgApps"];
  };
in {
  den = {
    lib.niksos = {
      mkMimeDefaults = mimeTypes: capability: let
        ranked = rankedProviders capability;
      in
        genAttrs mimeTypes (mimeType:
          ranked
          |> filter (provider: (provider.desktopId or null) != null && elem mimeType (provider.mimeTypes or mimeTypes))
          |> map (provider: provider.desktopId)
          |> unique)
        |> filterAttrs (_: desktopIds: desktopIds != []);

      mkMimeCapability = {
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
          homeManager = {config, ...}: {options = capability.options config;};

          xdgApps = {
            capabilities.${name} = mimeTypes;
          };
        };
    };

    classes = {
      xdgApps = {
        description = "Desktop application and MIME handler contributions";
      };
    };

    policies = {
      xdg-apps-to-home-manager = {user, ...}:
        lib.optional (builtins.elem "homeManager" user.classes) route;

      xdg-apps-to-standalone-home = {home, ...}:
        lib.optional (home.class == "homeManager") route;
    };

    default.includes = with den.policies; [
      xdg-apps-to-home-manager
      xdg-apps-to-standalone-home
      {
        homeManager = {config, ...}: let
          inherit (config.niksos.xdgApps) capabilities addedAssociations;
          defaults =
            capabilities
            |> mapAttrs (name: mimeTypes: mkMimeDefaults mimeTypes config.niksos.${name})
            |> attrValues
            |> zipAttrsWith (_: values: values |> concatLists |> unique);
          mimeMap = attrsOf (listOf nonEmptyStr);
        in {
          options.niksos.xdgApps = mkOption {
            type = submodule {
              options = {
                capabilities = mkOption {
                  type = mimeMap;
                  default = {};
                  description = "MIME types managed by each ranked program capability.";
                };
                addedAssociations = mkOption {
                  type = mimeMap;
                  default = {};
                  description = "Additional MIME associations not advertised by desktop entries.";
                };
              };
            };
            default = {};
          };

          config.xdg.mimeApps = mkIf (capabilities != {} || addedAssociations != {}) {
            enable = true;
            defaultApplications = defaults;
            associations.added = mapAttrs (_: unique) addedAssociations;
          };
        };
      }
    ];

    aspects.mimeapps = {
      homeManager = {
        xdg.configFile."mimeapps.list".force = true;
      };
    };
  };
}
