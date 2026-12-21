{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkOption mkOverride mkIf;
  inherit (lib.types) lines;
  cfg = config.security.polkit;
in {
  options.security.polkit = {
    enable = mkEnableOption "integration with the parent OS's Polkit authority";
    enablePkexecWrapper = mkEnableOption "a managed pkexec wrapper (the parent OS owns pkexec)";
    extraConfig = mkOption {
      type = lines;
      default = "";
      description = "Additional Polkit policy is reserved for the parent OS.";
    };
  };

  config = mkIf cfg.enable {
    security.polkit.enablePkexecWrapper = mkOverride 900 false;
    assertions = [
      {
        assertion = !cfg.enablePkexecWrapper;
        message = "System Manager does not install a pkexec wrapper; use the parent OS's pkexec.";
      }
      {
        assertion = cfg.extraConfig == "";
        message = "System Manager uses the parent OS Polkit authority and cannot install additional authorization rules.";
      }
    ];
    systemd.services.niksos-polkit = {
      description = "Check the parent OS Polkit authority for managed services";
      wants = ["polkit.service"];
      after = ["polkit.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "/usr/bin/systemctl is-active --quiet polkit.service";
      };
    };
  };
}
