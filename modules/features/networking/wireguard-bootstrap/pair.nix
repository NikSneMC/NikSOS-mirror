{
  aspect,
  withSecrets,
}: let
  inherit (builtins) elemAt match;
  addressOnly = address: elemAt (match "([^/]+)/[0-9]+" address) 0;
  hostRoute = address: let
    host = addressOnly address;
  in
    host
    + (
      if match ".*:.*" host != null
      then "/128"
      else "/32"
    );
  bootstrapRole = interface: local: remote: link: {
    includes = [aspect];
    os = withSecrets {key = local.key;} ({paths, ...}: {
      niksos.wireguard.bootstrapLinks.${interface} =
        {
          inherit (local) address;
          peerAddress = hostRoute remote.address;
          peerPublicKey = remote.publicKey;
          privateKeyFile = paths.key;
        }
        // link;
    });
  };
in
  {
    interface,
    host,
    guest,
    endpointAddress,
    listenInterface,
    listenPort ? 51820,
  }:
    assert addressOnly host.address != addressOnly guest.address && host.publicKey != guest.publicKey; {
      listener = bootstrapRole interface host guest {inherit listenInterface listenPort;};
      dialer = bootstrapRole interface guest host {
        endpoint = "${endpointAddress}:${toString listenPort}";
        persistentKeepalive = 25;
      };
    }
