{
  inputs,
  lib,
  ...
}: let
  inherit (builtins) attrNames attrValues concatMap toString;
  inherit (lib) concatStringsSep escapeShellArg filterAttrs genAttrs mkDefault mkIf mkOption optional types unique;
  placeholder = pkgs: pkgs.writeText "niksos-unresolved-secret" "Unresolved NikSOS secret stub\n";
in {
  den.lib.niksos = {
    mkAgenixRules = names: hosts:
      genAttrs names (name: {
        file = "secrets/${name}.age";
        hosts = map (host: host.name) hosts;
        publicKeys =
          hosts
          |> concatMap (
            host:
              (optional (host.hostKey != null) host.hostKey)
              ++ (concatMap (user: user.sshKeys) (attrValues host.users))
          )
          |> unique;
      });
  };
  flake-file.inputs = {
    agenix-template.url = "github:jhillyerd/agenix-template";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  den.aspects.secrets = {
    os = {
      config,
      pkgs,
      ...
    }: let
      unresolved = attrNames (filterAttrs (_: secret: toString secret.file == toString (placeholder pkgs)) config.age.secrets);
    in {
      imports = [inputs.agenix.nixosModules.age inputs.agenix-template.nixosModules.default];

      options.niksos.requiredAgenixSecrets = mkOption {
        type = types.listOf types.str;
        default = [];
        description = "Logical agenix secret names required by included features.";
      };

      config.age.secrets = genAttrs config.niksos.requiredAgenixSecrets (_: {
        file = mkDefault (placeholder pkgs);
      });

      config.system.preSwitchChecks.unresolvedSecrets = mkIf (unresolved != []) ''
        printf '%s\n' ${escapeShellArg ("Unresolved NikSOS secrets: " + concatStringsSep ", " unresolved)} >&2
        exit 1
      '';

      config.age.identityPaths = ["/etc/ssh/ssh_host_ed25519_key"];
    };
  };
}
