{inputs, ...}: {
  flake-file.inputs = {
    fuerteboote = {
      url = "github:hugoallaine/fuerteboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  den.aspects.fuerteboote = {
    os = {lib, ...}: let
      inherit (lib) mkDefault;
    in {
      imports = [inputs.fuerteboote.nixosModules.default];
      boot.loader.grub.secureBoot = {
        enable = true;
        autoEnrollKeys.enable = mkDefault true;
      };
    };
  };
}
