{inputs, ...}: {
  den.aspects.gamescope = {
    os = {
      programs.gamescope.enable = true;
    };

    nixos = {
      programs.gamescope.args = ["--rt"];
    };

    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/gamescope.nix"];
    };
  };
}
