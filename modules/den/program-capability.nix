{
  den,
  lib,
}: {
  name,
  baseAspect,
  metadata,
  roles ? ["primary"],
}: let
  inherit (builtins) removeAttrs;
  inherit (lib) genAttrs genAttrs' literalExpression mkMerge mkOption nameValuePair types;
  inherit (lib.strings) escapeShellArgs toSentenceCase;

  providerType = types.submodule ({config, ...}: {
    options =
      metadata
      // {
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
  selector = role: "as${toSentenceCase role}";
in {
  options.niksos.${name} =
    {
      providers = mkOption {
        type = types.attrsOf providerType;
        default = {};
        description = "Metadata registered by the included ${name} providers.";
      };
    }
    // genAttrs roles (role:
      mkOption {
        type = types.uniq providerType;
        default = throw "No provider selected for niksos.${name}.${role}. Include a provider's ${selector role} sub-aspect.";
        defaultText = literalExpression "throw \"No provider selected\"";
        description = "Metadata for the ${role} ${name}, selected by a provider's ${selector role} sub-aspect.";
      });

  provider = providerName: aspect:
    mkMerge [
      aspect
      {
        includes = [den.aspects.${baseAspect}];
        provides = genAttrs' roles (role:
          nameValuePair (selector role) {
            includes = [den.aspects.${providerName}];
            homeManager = {config, ...}: {
              niksos.${name}.${role} = removeAttrs config.niksos.${name}.providers.${providerName} ["escapedLaunchCommand"];
            };
          });
      }
    ];
}
