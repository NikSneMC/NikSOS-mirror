{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
in {
  options.services.resolved.enable = mkEnableOption "integration with the parent OS's systemd-resolved service";

  config = mkIf config.services.resolved.enable {
    systemd.services.niksos-resolved = {
      description = "Check the parent OS resolver for managed services";
      wants = ["systemd-resolved.service"];
      after = ["systemd-resolved.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "/usr/bin/systemctl is-active --quiet systemd-resolved.service";
      };
    };
  };
}
