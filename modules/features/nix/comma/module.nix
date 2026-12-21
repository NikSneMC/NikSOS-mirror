{inputs, ...}: {
  flake-file.inputs = {
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  den.aspects.comma = {
    systemManager = {
      imports = with inputs.system-manager.inputs; [
        "${nixpkgs}/nixos/modules/programs/command-not-found/command-not-found.nix"
        "${nixpkgs}/nixos/modules/programs/nix-index.nix"
      ];
    };

    os = {
      imports = [inputs.nix-index-database.nixosModules.default];

      programs.nix-index-database.comma.enable = true;
    };

    homeManager = {
      imports = [inputs.nix-index-database.homeModules.default];

      programs.nix-index-database.comma.enable = true;
    };
  };
}
