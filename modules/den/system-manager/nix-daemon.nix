{
  config,
  lib,
  ...
}: let
  cfg = config.nix;
  inherit (builtins) toString;
  inherit (lib) getBin mkOption mkIf mkAfter;
  inherit (lib.types) enum ints;
  daemon = "${getBin cfg.package}/bin/nix-daemon";
  dropIn = command: ''
    [Service]
    ExecStart=
    ExecStart=${command}
    CPUSchedulingPolicy=${cfg.daemonCPUSchedPolicy}
    IOSchedulingClass=${cfg.daemonIOSchedClass}
    IOSchedulingPriority=${toString cfg.daemonIOSchedPriority}
  '';
in {
  options.nix = {
    daemonCPUSchedPolicy = mkOption {
      type = enum ["other" "batch" "idle"];
      default = "other";
      description = "CPU scheduling policy for the managed Nix daemon.";
    };
    daemonIOSchedClass = mkOption {
      type = enum ["best-effort" "idle"];
      default = "best-effort";
      description = "I/O scheduling class for the managed Nix daemon.";
    };
    daemonIOSchedPriority = mkOption {
      type = ints.between 0 7;
      default = 4;
      description = "I/O scheduling priority for the managed Nix daemon.";
    };
  };

  config = mkIf cfg.enable {
    nix.extraOptions = mkAfter ''
      !include /etc/nix/nix.custom.conf
    '';

    environment.etc = {
      "systemd/system/nix-daemon.service.d/50-system-manager.conf".text = dropIn "${daemon} --daemon";
      "systemd/system/nix-daemon@.service.d/50-system-manager.conf".text = dropIn "@${daemon} nix-daemon --for-socket-activation";
    };
  };
}
