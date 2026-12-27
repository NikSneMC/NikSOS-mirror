{
  den,
  lib,
  ...
}: let
  inherit (builtins) listToAttrs map;
  inherit (lib) mkOption nameValuePair optional types;
in {
  imports = [./addresses.nix];

  den = {
    attributes.sshHostIdentities = {
      description = "Public host identities for SSH verification";
      type = types.submodule {
        options = {
          name = mkOption {type = types.nonEmptyStr;};
          hostKey = mkOption {type = types.nonEmptyStr;};
          scope = mkOption {type = types.nullOr types.str;};
        };
      };
    };

    policies.discover-ssh = {host, ...}: [
      (den.lib.niksos.discover "sshHostIdentities" host)
    ];

    aspects.hosts-file = {
      includes = with den.policies; [discover-ssh];

      sshHostIdentities = {host, ...}:
        optional (host.hostKey != null) {
          inherit (host) name hostKey;
          scope = host.inventoryScope;
        };

      nixos = {sshHostIdentities, ...}: {
        programs.ssh.knownHosts =
          sshHostIdentities
          |> map (peer:
            nameValuePair peer.name {
              hostNames = [peer.name];
              publicKey = peer.hostKey;
            })
          |> listToAttrs;
      };
    };
  };
}
