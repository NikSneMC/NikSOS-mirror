{
  config,
  lib,
  ...
}: let
  inherit (lib) optional mkIf concatLines;
  accounts =
    optional (config.services.colord.enable or false) ''u colord - "Color management daemon" /var/lib/colord''
    ++ optional (config.services.printing.enable or false) ''u cups -:lp "Printing daemon" /var/empty''
    ++ optional (config.services.printing.enable or false) "g lpadmin -"
    ++ optional (config.services.avahi.enable or false) ''u avahi - "Avahi service account" /var/empty''
    ++ optional (config.security.rtkit.enable or false) ''u rtkit - "RealtimeKit daemon" -''
    ++ optional (config.services.greetd.enable or false) ''u niksos-greeter - "NikSOS graphical login" /run/niksos-greeter''
    ++ optional (config.virtualisation.docker.enable or false) "g docker -"
    ++ optional (config.hardware.sane.enable or false) "g scanner -"
    ++ optional (config.services.pipewire.enable or false) "g pipewire -";
in {
  config = mkIf (accounts != []) {
    environment.etc."sysusers.d/90-niksos-services.conf".text = concatLines accounts;

    systemd.services.niksos-service-accounts = {
      description = "Provision managed service accounts before tmpfiles";
      requiredBy = ["sysinit-reactivation.target"];
      before = ["sysinit-reactivation.target"];
      after = ["local-fs.target"];
      partOf = ["sysinit-reactivation.target"];
      unitConfig.DefaultDependencies = false;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "/usr/bin/systemd-sysusers /etc/sysusers.d/90-niksos-services.conf";
      };
    };
  };
}
