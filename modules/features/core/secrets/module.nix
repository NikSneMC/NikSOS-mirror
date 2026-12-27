{
  inputs,
  lib,
  ...
}: let
  inherit (builtins) attrNames toString;
  inherit (lib) concatStringsSep escapeShellArg filterAttrs genAttrs mkDefault mkIf;

  placeholder = pkgs: pkgs.writeText "niksos-unresolved-secret" "Unresolved NikSOS secret stub\n";
in {
  flake-file.inputs = {
    agenix-template.url = "github:jhillyerd/agenix-template";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  imports = [./contract.nix];

  den.aspects.secrets = {
    nixos = {
      config,
      pkgs,
      ...
    }: let
      unresolved = attrNames (filterAttrs (_: secret: toString secret.file == toString (placeholder pkgs)) config.age.secrets);
    in {
      imports = [
        inputs.agenix.nixosModules.age
        inputs.agenix-template.nixosModules.default
        ./rekey-options.nix
      ];

      config = {
        age = {
          secrets = genAttrs config.niksos.requiredAgenixSecrets (_: {
            file = mkDefault (placeholder pkgs);
          });

          identityPaths = ["/etc/ssh/ssh_host_ed25519_key"];
        };

        system.preSwitchChecks.unresolvedSecrets = mkIf (unresolved != []) ''
          printf '%s\n' ${escapeShellArg ("Unresolved NikSOS secrets: " + concatStringsSep ", " unresolved)} >&2
          exit 1
        '';
      };
    };
  };
}
