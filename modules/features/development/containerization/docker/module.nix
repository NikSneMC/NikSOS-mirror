{
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkDefault;
in {
  den.aspects.docker = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/virtualisation/docker.nix"];
    };

    provides.to-users = {
      user = {
        extraGroups = ["docker"];
      };
    };

    os = {
      virtualisation.docker = {
        enable = true;
        storageDriver = mkDefault "btrfs";

        autoPrune.enable = true;
        daemon.settings.live-restore = false;
      };
    };
  };
}
