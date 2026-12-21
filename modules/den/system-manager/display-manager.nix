{
  config,
  lib,
  nixosModulesPath,
  ...
}: let
  inherit (lib) mkIf;
  cfg = config.services.displayManager;
  upstream = "${nixosModulesPath}/services/display-managers";
in {
  imports = [
    "${upstream}/default.nix"
    "${upstream}/generic.nix"
  ];

  config = {
    assertions = [
      {
        assertion = !cfg.generic.enable && cfg.generic.execCmd == null;
        message = "Use a System Manager-compatible display-manager service instead of the legacy generic launcher.";
      }
    ];
    systemd.user.packages = mkIf cfg.enable cfg.sessionPackages;
  };
}
