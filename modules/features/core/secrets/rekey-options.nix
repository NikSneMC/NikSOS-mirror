{lib, ...}: let
  inherit (lib) mkEnableOption mkOption types;
in {
  options.niksos = {
    requiredAgenixSecrets = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Logical agenix secret names required by included features.";
    };

    agenixRekey = {
      enable = mkEnableOption "explicit host-local agenix-rekey bindings (requires the secrets-rekey aspect)";
      hostPubkey = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Explicit host recipient, never a private identity or a placeholder.";
      };

      masterIdentities = mkOption {
        type = types.listOf (types.submodule {
          options = {
            identity = mkOption {
              type = types.str;
              description = "Operator identity path as a runtime string; do not use a Nix path containing a private key.";
            };

            pubkey = mkOption {
              type = types.str;
              description = "Explicit public recipient paired with this operator identity.";
            };
          };
        });

        default = [];
        description = "Shared operator metadata; no identity is read during evaluation or builds.";
      };

      localStorageDir = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = "Private flake-root-relative directory dedicated to this host's rekeyed ciphertext.";
      };

      secrets = mkOption {
        type = types.attrsOf types.path;
        default = {};
        description = "Logical names mapped to operator-encrypted sources. Only requiredAgenixSecrets are bound.";
      };
    };
  };
}
