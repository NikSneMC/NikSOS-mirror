{
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkIf;
in {
  den.aspects.avahi = {
    systemManager = {
      config,
      pkgs,
      ...
    }: let
      account = pkgs.writeText "niksos-avahi.conf" ''
        u avahi - "Avahi service account" /var/empty
      '';
    in {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/services/networking/avahi-daemon.nix"];
      config = mkIf config.services.avahi.enable {
        users.users.avahi.enable = false;
        systemd.services.niksos-avahi-account = {
          description = "Provision the Avahi service account";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = [
              "/usr/bin/systemd-sysusers ${account}"
              "/usr/bin/install -d -o avahi -g avahi /run/avahi-daemon"
            ];
          };
        };
        systemd.sockets.avahi-daemon = {
          after = ["niksos-avahi-account.service"];
          requires = ["niksos-avahi-account.service"];
        };
      };
    };

    nixos = {
      services.avahi.nssmdns4 = true;
    };

    os = {
      services.avahi = {
        enable = true;
        openFirewall = true;
      };
    };
  };
}
