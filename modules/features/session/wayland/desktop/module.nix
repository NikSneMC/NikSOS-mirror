{
  den,
  lib,
  ...
}: let
  inherit (builtins) isList mapAttrs;
  inherit (lib) any filterAttrs mkOption toList types;
  inherit (lib.types) addCheck attrs attrsOf bool coercedTo either enum listOf nonEmptyListOf nonEmptyStr nullOr submodule uniq;
  inherit (lib.types.ints) unsigned;

  argv = {
    __argv = [];
    __functor = self: arg: self // {__argv = self.__argv ++ toList arg;};
  };
  commandArgs = coercedTo (addCheck attrs (value: value ? __argv && value ? __functor)) (value: value.__argv) (nonEmptyListOf nonEmptyStr);

  behavior = {
    scratchpad = mkOption {
      type = nullOr (submodule {
        options = {
          field = mkOption {type = enum ["appId" "title"];};
          value = mkOption {type = nonEmptyStr;};
        };
      });
      default = null;
      description = "Exact window match to close if present instead of launching the command.";
    };
    repeat = mkOption {
      type = bool;
      default = false;
      description = "Repeat the action while the key is held.";
    };
    allowWhenLocked = mkOption {
      type = bool;
      default = false;
      description = "Allow the shortcut while the session is locked.";
    };
    cooldownMs = mkOption {
      type = nullOr unsigned;
      default = null;
      description = "Minimum interval between activations, in milliseconds.";
    };
  };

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
    fromClass = "desktop";
    intoClass = "homeManager";
    path = ["niksos" "desktop"];
  };
in {
  den = {
    lib.niksos = {
      inherit argv;
      mkScratchpadBind = match: bind: bind // {scratchpad = match;};
    };

    classes = {
      desktop = {
        description = "Component-owned desktop bindings and rules";
      };
    };

    policies = {
      desktop-to-home-manager = {user, ...}:
        lib.optional (builtins.elem "homeManager" user.classes) route;

      desktop-to-standalone-home = {home, ...}:
        lib.optional (home.class == "homeManager") route;
    };

    default.includes = with den.policies; [
      desktop-to-home-manager
      desktop-to-standalone-home
      {
        homeManager = {config, ...}: {
          options.niksos.desktop = mkOption {
            default = {};
            type = submodule {
              options = {
                binds = mkOption {
                  default = {};
                  description = "Portable shortcuts keyed by key chord.";
                  type = attrsOf (uniq (submodule {
                    options =
                      behavior
                      // {
                        description = mkOption {type = nonEmptyStr;};
                        command = mkOption {
                          description = "Argument vector, optionally built with den.lib.niksos.argv, or a selected program capability to launch.";
                          type = either commandArgs (submodule {
                            options = {
                              capability = mkOption {type = nonEmptyStr;};
                              role = mkOption {
                                type = enum ["primary" "secondary"];
                                default = "primary";
                              };
                            };
                          });
                        };
                        optional = mkOption {
                          type = bool;
                          default = false;
                          description = "Omit this shortcut when its program role is not selected.";
                        };
                      };
                  }));
                };

                window_rules = rules {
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
                layer_rules = rules {
                  namespaces = mkOption {type = types.nonEmptyListOf nonEmptyStr;};
                  backdrop = flag;
                  private = flag;
                };

                resolvedBinds = mkOption {
                  readOnly = true;
                  type = attrsOf (submodule {
                    options =
                      behavior
                      // {
                        description = mkOption {type = nonEmptyStr;};
                        command = mkOption {type = nonEmptyListOf nonEmptyStr;};
                      };
                  });
                  description = "Desktop shortcuts with program roles resolved to argument vectors.";
                };
              };
            };
          };

          config.niksos.desktop.resolvedBinds = let
            roleRanks = {
              primary = 1;
              secondary = 2;
            };
            capability = command: config.niksos.${command.capability};
          in
            config.niksos.desktop.binds
            |> filterAttrs (_: {
              command,
              optional,
              ...
            }:
              !optional
              || isList command
              || any (name: (capability command).providers.${name}.priority == roleRanks.${command.role}) (capability command).providerOrder)
            |> mapAttrs (_: bind: let
              inherit (bind) command;
            in
              (builtins.removeAttrs bind ["optional"])
              // {
                command =
                  if isList command
                  then command
                  else (capability command).${command.role}.launchCommand;
              });
        };
      }
    ];
  };
}
