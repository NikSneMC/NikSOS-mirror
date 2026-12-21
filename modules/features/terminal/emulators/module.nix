{
  den,
  lib,
  ...
}: let
  inherit (lib) head mkOption optionalAttrs types unique;
  inherit (den.lib.niksos) argv mkProgramCapability rankedProviders;
in {
  den = {
    lib.niksos.terminalEmulator = mkProgramCapability {
      name = "terminalEmulator";
      baseAspect = "terminal-emulator";
      roles = ["primary" "secondary"];
      metadata = {
        desktopId = mkOption {
          type = types.nonEmptyStr;
          description = "Desktop entry ID, including the .desktop suffix.";
        };
        appId = mkOption {
          type = types.nonEmptyStr;
          description = "Wayland application ID of terminal windows.";
        };
      };
    };

    aspects.terminal-emulator = {
      desktop = {
        window_rules = [
          {
            capability.name = "terminalEmulator";
            blur = true;
          }
        ];

        binds = {
          "Mod+T" = {
            description = "Launch terminal";
            command = argv "xdg-terminal-exec";
          };
        };
      };
      homeManager = {config, ...}: let
        ranked = rankedProviders config.niksos.terminalEmulator;
      in {
        options = den.lib.niksos.terminalEmulator.options config;

        config = {
          home.sessionVariables = optionalAttrs (ranked != []) {
            TERMINAL = (head ranked).escapedLaunchCommand;
          };

          xdg.terminal-exec = {
            enable = true;
            settings = optionalAttrs (ranked != []) {
              default = ranked |> map (provider: provider.desktopId) |> unique;
            };
          };
        };
      };
    };
  };
}
