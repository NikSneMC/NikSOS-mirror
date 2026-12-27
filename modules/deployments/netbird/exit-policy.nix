site: let
  inherit (builtins) mapAttrs;
  inherit (site) auto exits upstreamRoutes;

  router = "exit-${auto.upstreamExit}";
in {
  peers = {
    ${router} = exits.${auto.upstreamExit}.peer;
    auto-upstream = auto.upstreamPeer;
  };

  groups = {
    auto-egress = {
      name = "auto-egress";
      peers = ["auto-upstream"];
    };

    auto-upstream = {
      name = "auto-upstream";
      peers = [router];
    };
  };

  pingPolicies.auto-hop = {
    name = "auto to overseas exit";
    ruleName = "Auto peer to overseas exit";
    sources = ["auto-egress"];
    destinations = ["auto-upstream"];
  };

  routes =
    mapAttrs (_: network: {
      inherit network;

      description = "Overseas upstream for the isolated auto peer";
      peer = router;
      groups = ["auto-egress"];
      skipAutoApply = false;
    })
    upstreamRoutes;
}
