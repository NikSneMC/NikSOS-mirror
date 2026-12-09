{
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption types;
  inherit (den.lib) niksos;
in {
  den = {
    lib.niksos.terminalEmulator = niksos.mkProgramCapability {
      name = "terminalEmulator";
      baseAspect = "terminal-emulator";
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
      homeManager = {config, ...}: let
        inherit (config.niksos.terminalEmulator) primary;
      in {
        options = niksos.terminalEmulator.options config;

        config = {
          home.sessionVariables.TERMINAL = primary.escapedLaunchCommand;

          xdg.terminal-exec = {
            enable = true;
            settings.default = [primary.desktopId];
          };
        };
      };
    };
  };
}
