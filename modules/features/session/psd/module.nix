{inputs, ...}: {
  den.aspects.psd = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/services/desktops/profile-sync-daemon.nix"];
    };

    os = {
      services.psd = {
        enable = true;
        resyncTimer = "10m";
      };
    };
  };
}
