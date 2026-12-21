{inputs, ...}: {
  den.aspects.upower = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/services/hardware/upower.nix"];
    };

    os = {
      services.upower.enable = true;
    };
  };
}
