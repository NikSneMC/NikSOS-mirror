{lib}: {
  peers,
  routing,
}: let
  inherit (builtins) attrNames head length listToAttrs mapAttrs removeAttrs;
  inherit (lib) assertMsg filterAttrs mapAttrsToList;

  named = kind: pairs: let
    result = listToAttrs pairs;
  in
    assert assertMsg (length (attrNames result) == length pairs) "Duplicate NetBird ${kind}"; result;

  key = id: {age = "${id}-netbird-setup";};
  setupKeys =
    peers
    |> filterAttrs (_: peer: peer ? setupKey)
    |> mapAttrsToList (id: peer: {
      name = (key id).age;
      value = peer.setupKey;
    })
    |> named "setup key";

  enrolled = id: peer: {
    inherit (peer) host;
    peer = peer.name;
    setupKey = key id;
  };

  exits =
    peers
    |> filterAttrs (_: peer: peer ? exit)
    |> mapAttrsToList (id: peer: {
      name = peer.exit.region;
      value = (removeAttrs peer.exit ["region"]) // enrolled id peer // {interface = peer.interface or "netbird0";};
    })
    |> named "exit region";

  lans = peers |> filterAttrs (_: peer: peer ? lan) |> mapAttrsToList (id: peer: peer.lan // enrolled id peer);

  managedPeers =
    peers
    |> filterAttrs (_: peer: peer ? netbird.peerId)
    |> mapAttrs (_: peer: {
      inherit (peer) name;
      id = peer.netbird.peerId;
      ip = peer.address;
      expiration = peer.expiration or null;
    });

  resolveTransit = {
    entryPeer,
    upstreamPeer,
    settings,
    ...
  } @ routing: let
    entry = peers.${entryPeer};
    upstream = peers.${upstreamPeer};
  in
    assert assertMsg (entry.host == upstream.host) "NetBird transit legs must share a host";
      (removeAttrs routing ["entryPeer" "upstreamPeer"])
      // {
        inherit (entry) host;
        peer = entry.name;
        upstreamPeer = upstream.name;
        addresses = {
          ${settings.entry} = entry.address;
          ${settings.upstream} = upstream.address;
        };

        entryKey = key entryPeer;
        upstreamKey = key upstreamPeer;
        settings =
          settings
          // {
            entryLeg = entry.transit // {peer = entry.name;};
            upstreamLeg = upstream.transit // {peer = upstream.name;};
          };
      };
in {
  inherit peers setupKeys exits managedPeers;
  upstreamRoutes = routing.upstreamRoutes or {};
  lan = assert assertMsg (length lans <= 1) "Only one LAN peer is supported per deployment";
    if lans == []
    then null
    else head lans;
  transit =
    if routing ? auto
    then resolveTransit routing.auto
    else null;
}
