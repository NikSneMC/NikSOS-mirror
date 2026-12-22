{lib, ...}: let
  inherit (lib) mkOption types;
in {
  options.niksos.agenixRules = mkOption {
    type = types.attrsOf (types.submodule {
      options = {
        file = mkOption {
          type = types.strMatching "secrets/[a-zA-Z0-9._-]+[.]age";
          description = "Repository-relative encrypted file.";
        };
        hosts = mkOption {
          type = types.listOf types.str;
          description = "Den host names that receive this secret.";
        };
        publicKeys = mkOption {
          type = types.listOf types.str;
          description = "Recipient public keys for the agenix CLI.";
        };
      };
    });
    default = {};
    description = "Private agenix declarations keyed by logical secret name.";
  };
}
