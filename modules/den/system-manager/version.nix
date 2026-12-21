{
  config,
  lib,
  nixosModulesPath,
  options,
  pkgs,
  ...
}: let
  inherit (builtins) removeAttrs;
  inherit (lib) mkOption recursiveUpdate;
  inherit (lib.types) nullOr str;
  upstream = import "${nixosModulesPath}/misc/version.nix" {inherit config lib options pkgs;};
in
  upstream
  // {
    options = recursiveUpdate (removeAttrs upstream.options ["boot"]) {
      system.image = {
        id = mkOption {
          type = nullOr str;
          default = null;
          description = "Optional image identifier in Nix profile metadata.";
        };
        version = mkOption {
          type = nullOr str;
          default = null;
          description = "Optional image version in Nix profile metadata.";
        };
      };
    };
    config = recursiveUpdate upstream.config {
      environment.etc = {
        "os-release".enable = false;
        "lsb-release".enable = false;
        "niksos/nix-platform-release".text = config.environment.etc."os-release".text;
      };
    };
  }
