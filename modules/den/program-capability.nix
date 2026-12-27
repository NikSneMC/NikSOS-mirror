{
  den,
  lib,
}: {
  name,
  baseAspect,
  metadata,
  launchable ? true,
  roles ? ["primary"],
}: let
  inherit (builtins) attrNames groupBy length removeAttrs;
  inherit (lib) attrByPath concatStringsSep filterAttrs findFirst genAttrs genAttrs' literalExpression mkMerge mkOption nameValuePair optionalAttrs sortOn types;
  inherit (lib.strings) escapeShellArgs toSentenceCase;

  roleRanks = {
    primary = 1;
    secondary = 2;
  };
  selector = role: "as${toSentenceCase role}";

  providerType = types.submodule ({config, ...}: {
    options =
      metadata
      // {
        priority = mkOption {
          type = types.ints.unsigned;
          default = 0;
          description = "Selection rank for this purpose. One is highest; zero leaves the provider unranked.";
        };
      }
      // optionalAttrs launchable {
        launchCommand = mkOption {
          type = types.nonEmptyListOf types.nonEmptyStr;
          description = "Executable followed by the arguments used to launch the program.";
        };
        escapedLaunchCommand = mkOption {
          type = types.nonEmptyStr;
          readOnly = true;
          default = escapeShellArgs config.launchCommand;
          defaultText = literalExpression "lib.escapeShellArgs config.launchCommand";
          description = "Shell-escaped string derived from launchCommand.";
        };
      };
  });
  providerAt = aspectPath: providerName: aspect:
    mkMerge [
      aspect
      {
        includes = [den.aspects.${baseAspect}];
        provides = genAttrs' roles (role:
          nameValuePair (selector role) {
            includes = [
              (attrByPath aspectPath (throw "Missing program aspect ${concatStringsSep "." aspectPath}") den.aspects)
            ];

            homeManager = {
              niksos.${name}.providers.${providerName}.priority = roleRanks.${role};
            };
          });
      }
    ];
in {
  inherit providerAt;
  provider = providerName: providerAt [providerName] providerName;

  options = config: let
    inherit (config.niksos.${name}) providers providerOrder;
    priorityOf = providerName: providers.${providerName}.priority;
    ranked = attrNames (filterAttrs (_: provider: provider.priority > 0) providers);
    duplicates = filterAttrs (_: candidates: length candidates > 1) (groupBy (providerName: toString (priorityOf providerName)) ranked);
    conflicts = attrNames duplicates |> map (rank: "${rank}: ${concatStringsSep ", " duplicates.${rank}}");
  in {
    niksos.${name} =
      {
        providers = mkOption {
          type = types.attrsOf providerType;
          default = {};
          description = "Metadata registered by the included ${name} providers.";
        };
        providerOrder = mkOption {
          type = types.listOf types.str;
          readOnly = true;
          default =
            if conflicts == []
            then sortOn priorityOf ranked
            else throw "Conflicting priorities for niksos.${name}.providers (${concatStringsSep "; " conflicts}).";
          defaultText = literalExpression "providers with positive priority, sorted by priority";
          description = "Names of ranked providers in priority order.";
        };
      }
      // genAttrs roles (role: let
        rank = roleRanks.${role};
        selected = findFirst (providerName: priorityOf providerName == rank) null providerOrder;
      in
        mkOption {
          type = providerType;
          readOnly = true;
          default =
            if selected != null
            then removeAttrs providers.${selected} ["escapedLaunchCommand"]
            else throw "No provider selected for niksos.${name}.${role}. Set priority ${toString rank} or include a provider's ${selector role} sub-aspect.";
          defaultText = literalExpression "provider at priority ${toString rank}";
          description = "Metadata for the ${role} ${name}.";
        });
  };
}
