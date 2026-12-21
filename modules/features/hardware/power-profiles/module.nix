{inputs, ...}: {
  den.aspects.power-profiles = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/services/hardware/power-profiles-daemon.nix"];
    };

    os = {
      services.power-profiles-daemon.enable = true;
    };
  };
}
