{
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkDefault;
  inherit (lib.modules) importApply;
in {
  flake-file.inputs = {
    catppuccin.url = "github:catppuccin/nix";
  };

  den.aspects.theme = {
    provides.system = {
      os = {
        imports = [./options.nix];
        catppuccin.cache.enable = true;
      };

      nixos = {
        imports = [inputs.catppuccin.nixosModules.catppuccin];
        catppuccin.cursors.enable = mkDefault false;
      };

      systemManager = {
        imports = [(importApply "${inputs.catppuccin}/modules/global.nix" {catppuccinModules = [];})];
      };
    };

    homeManager = {
      imports = [
        ./options.nix
        inputs.catppuccin.homeModules.catppuccin
      ];
      catppuccin.cursors.enable = mkDefault false;
    };
  };
}
