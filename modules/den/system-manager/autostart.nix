{
  config,
  lib,
  nixosModulesPath,
  ...
}: let
  inherit (lib) mkOption mkIf;
  inherit (lib.types) attrsOf path;
in {
  imports = ["${nixosModulesPath}/config/xdg/autostart.nix"];

  options.systemd.user.generators = mkOption {
    type = attrsOf path;
    default = {};
    description = "User generator overrides. System Manager leaves global generators to the parent OS.";
  };

  config = {
    assertions = [
      {
        assertion = config.systemd.user.generators == {};
        message = "System Manager cannot mask or replace the parent OS's global systemd user generators.";
      }
    ];
    environment.sessionVariables.XDG_CONFIG_DIRS = mkIf config.xdg.autostart.install [
      "/run/system-manager/sw/etc/xdg"
      "/etc/xdg"
    ];
  };
}
