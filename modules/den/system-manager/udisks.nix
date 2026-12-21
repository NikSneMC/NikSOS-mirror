{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
in {
  options.services.udisks2.enable = mkEnableOption "use of the parent OS's UDisks service";

  config = mkIf config.services.udisks2.enable {
    systemd.services.niksos-udisks = {
      description = "Check the parent OS UDisks service for managed desktops";
      wants = ["udisks2.service"];
      after = ["udisks2.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "/usr/bin/systemctl is-active --quiet udisks2.service";
      };
    };
  };
}
