{
  den,
  lib,
  ...
}: let
  inherit (builtins) isList mapAttrs;
  inherit (lib) any filterAttrs mkOption;
  inherit (lib.types) attrsOf bool either enum nonEmptyListOf nonEmptyStr nullOr submodule uniq;
  inherit (lib.types.ints) unsigned;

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
in {
  den.lib.niksos.mkScratchpadBind = match: bind: bind // {scratchpad = match;};

  den.classes.desktopBinds.description = "Portable desktop keyboard shortcuts";

  den.policies.desktop-binds-to-home-manager = {user, ...}:
    lib.optional (builtins.elem "homeManager" user.classes) (den.lib.policy.route {
      fromClass = "desktopBinds";
      intoClass = "homeManager";
      path = ["niksos" "desktopBinds"];
    });

  den.default.includes = [
    den.policies.desktop-binds-to-home-manager
    {
      homeManager = {config, ...}: {
        options.niksos.desktopBinds = mkOption {
          default = {};
          description = "Portable shortcuts keyed by key chord.";
          type = attrsOf (uniq (submodule {
            options =
              behavior
              // {
                description = mkOption {type = nonEmptyStr;};
                command = mkOption {
                  description = "Argument vector or a selected program capability to launch.";
                  type = either (nonEmptyListOf nonEmptyStr) (submodule {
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

        options.niksos.resolvedDesktopBinds = mkOption {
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

        config.niksos.resolvedDesktopBinds = let
          roleRanks = {
            primary = 1;
            secondary = 2;
          };
          capability = command: config.niksos.${command.capability};
        in
          config.niksos.desktopBinds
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
}
