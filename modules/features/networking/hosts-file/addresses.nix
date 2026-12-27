{
  den,
  lib,
  ...
}: let
  inherit (builtins) any attrValues concatMap elem filter listToAttrs map;
  inherit (lib) concatLines mkOption nameValuePair optionals sort types;

  addresses = mkOption {type = types.listOf types.nonEmptyStr;};
in {
  den = {
    attributes.hostAddresses = {
      description = "Addresses advertised for local name resolution";
      type = types.submodule {
        options = {
          name = mkOption {type = types.nonEmptyStr;};
          lan = addresses;
          remote = addresses;
        };
      };
    };

    policies.discover-addresses = {host, ...}: let
      visible = source: source.addressScope == host.inventoryScope || elem source.addressScope host.visibleInventoryScopes;
    in [(den.lib.niksos.discoverWhere visible "hostAddresses" host)];

    schema.host.options = {
      addressScope = mkOption {
        type = types.nullOr types.nonEmptyStr;
        default = null;
        description = "Owner of address records, including those on independent management hosts";
      };

      addrs = lib.genAttrs ["lan" "public" "vpn"] (_:
        mkOption {
          type = types.attrsOf types.nonEmptyStr;
          default = {};
        });
    };

    aspects.host-addresses = {
      includes = with den.policies; [discover-addresses];

      hostAddresses = {host, ...}: {
        inherit (host) name;
        lan = attrValues host.addrs.lan;
        remote = attrValues host.addrs.vpn ++ attrValues host.addrs.public;
      };

      nixos = {
        host,
        hostAddresses,
        sshHostIdentities,
        ...
      }: let
        peers =
          hostAddresses
          |> sort (a: b: a.name < b.name);
        addressesFor = peer: optionals (host.addrs.lan != {}) peer.lan ++ peer.remote;
        hasKey = peer: any (identity: identity.name == peer.name) sshHostIdentities;
      in {
        networking.extraHosts =
          peers
          |> filter (peer: peer.name != host.name)
          |> concatMap (peer: addressesFor peer |> map (address: "${address} ${peer.name}"))
          |> concatLines;

        programs.ssh.knownHosts =
          peers
          |> filter hasKey
          |> map (peer: nameValuePair peer.name {hostNames = addressesFor peer;})
          |> listToAttrs;
      };
    };
  };
}
