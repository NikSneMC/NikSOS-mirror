{inputs, ...}: {
  flake-file.inputs = {
    nh-system-manager.url = "github:XYenon/nh/feat/system-manager";
  };

  den.aspects.nh = {
    os = {inputs', ...}: {
      programs.nh = {
        enable = true;
        package = inputs'.nh-system-manager.packages.default;
        clean = {
          enable = true;
          extraArgs = "--keep-since 4d --keep 3";
        };
      };
    };

    systemManager = {
      config,
      lib,
      ...
    }: let
      inherit (lib) mkIf mkForce;
    in {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/nh.nix"];
      config = mkIf (!config.nix.enable) {
        programs.nh.clean.enable = mkForce false;
      };
    };
  };
}
