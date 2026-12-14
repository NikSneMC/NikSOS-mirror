{
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption optional types;
  inherit (types) bool enum listOf nonEmptyStr nullOr submodule;
  nullable = type:
    mkOption {
      type = nullOr type;
      default = null;
    };
  flag = mkOption {
    type = bool;
    default = false;
  };
  windowMatch = submodule {
    options = {
      appId = nullable nonEmptyStr;
      title = nullable nonEmptyStr;
    };
  };
  rules = schema:
    mkOption {
      type = listOf (submodule {options = schema;});
      default = [];
    };
  route = den.lib.policy.route {
    fromClass = "desktopRules";
    intoClass = "homeManager";
    path = ["niksos" "desktopRules"];
  };
in {
  den.classes.desktopRules.description = "Component-owned window and layer rules";
  den.policies.desktop-rules-to-user = {user, ...}: optional (builtins.elem "homeManager" user.classes) route;
  den.policies.desktop-rules-to-home = {home, ...}: optional (home.class == "homeManager") route;

  den.default.includes = [
    den.policies.desktop-rules-to-user
    den.policies.desktop-rules-to-home
    {
      homeManager.options.niksos.desktopRules = mkOption {
        default = {};
        type = submodule {
          options = {
            window = rules {
              matches = mkOption {
                type = listOf windowMatch;
                default = [];
              };
              capability = nullable (submodule {
                options = {
                  name = mkOption {type = nonEmptyStr;};
                  scope = mkOption {
                    type = enum ["all" "primary"];
                    default = "all";
                  };
                };
              });
              workspace = nullable types.ints.positive;
              floating = flag;
              fullscreen = flag;
              maximized = flag;
              blur = flag;
              private = flag;
            };
            layer = rules {
              namespaces = mkOption {type = types.nonEmptyListOf nonEmptyStr;};
              backdrop = flag;
              private = flag;
            };
          };
        };
      };
    }
  ];
}
