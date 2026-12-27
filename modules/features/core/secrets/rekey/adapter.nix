{
  config,
  lib,
  ...
}: let
  inherit (builtins) elem map match;
  inherit (lib) all escapeShellArg filterAttrs hasPrefix mapAttrs mkDefault mkIf trim;
  cfg = config.niksos.agenixRekey;
  dummyPubkey = "age1qyqszqgpqyqszqgpqyqszqgpqyqszqgpqyqszqgpqyqszqgpqyqs3290gq";
  validRecipient = value:
    value
    != null
    && match "(ssh-(ed25519|rsa) [A-Za-z0-9+/=]+( .*)?|age1[0-9a-z]+)" (trim value) != null
    && trim value != dummyPubkey;
  validIdentity = identity:
    hasPrefix "/" identity
    && !hasPrefix "/nix/store/" identity
    && match "[^\n\r]+" identity != null;
  selected = filterAttrs (name: _: elem name config.niksos.requiredAgenixSecrets) cfg.secrets;
in {
  imports = [../rekey-options.nix];

  config = {
    niksos.agenixRekey.enable = mkDefault true;

    assertions = [
      {
        assertion = cfg.enable;
        message = "Import secrets-rekey only for explicitly opted-in hosts.";
      }
      {
        assertion = cfg.localStorageDir != null;
        message = "agenix-rekey requires a private, host-exclusive localStorageDir.";
      }
    ];

    age = mkIf cfg.enable {
      rekey = {
        hostPubkey =
          if validRecipient cfg.hostPubkey
          then trim cfg.hostPubkey
          else throw "agenix-rekey requires an explicit non-placeholder host recipient.";
        storageMode = "local";
        localStorageDir =
          if cfg.localStorageDir != null
          then cfg.localStorageDir
          else throw "agenix-rekey requires a host-exclusive localStorageDir.";
        masterIdentities =
          if cfg.masterIdentities != [] && all (entry: validIdentity entry.identity && validRecipient entry.pubkey) cfg.masterIdentities
          then
            map (entry: {
              identity = escapeShellArg entry.identity;
              pubkey = trim entry.pubkey;
            })
            cfg.masterIdentities
          else throw "agenix-rekey requires explicit operator public recipients and absolute runtime identity paths outside the Nix store.";
      };
      secrets = mapAttrs (_: source: {rekeyFile = source;}) selected;
    };
  };
}
