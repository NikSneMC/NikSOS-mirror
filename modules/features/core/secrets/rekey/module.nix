{inputs, ...}: let
  adapter = {
    imports = [
      inputs.agenix.nixosModules.age
      inputs.agenix-rekey.nixosModules.default
      ./adapter.nix
    ];
  };
in {
  flake-file.inputs.agenix-rekey = {
    url = "github:oddlama/agenix-rekey/11b98ab2da10216a9a374db1167d8a9b5b1fda31";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.nixosModules.agenix-rekey = adapter;

  den.aspects.secrets-rekey = {
    nixos = adapter;
  };
}
