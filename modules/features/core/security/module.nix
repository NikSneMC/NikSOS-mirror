{
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkIf;
in {
  den.aspects.security = {
    systemManager = {
      config,
      pkgs,
      ...
    }: let
      account = pkgs.writeText "niksos-rtkit.conf" ''
        u rtkit - "RealtimeKit daemon" -
      '';
    in {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/security/rtkit.nix"];
      config = mkIf config.security.rtkit.enable {
        users.users.rtkit.enable = false;
        systemd.services.niksos-rtkit-account = {
          description = "Provision the RealtimeKit service account";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "/usr/bin/systemd-sysusers ${account}";
          };
        };
        systemd.services.rtkit-daemon = {
          after = ["niksos-rtkit-account.service"];
          requires = ["niksos-rtkit-account.service"];
        };
      };
    };

    os = {
      security.rtkit.enable = true;
    };
  };
}
