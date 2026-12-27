region: exit: let
  clientGroup = "${region}-exit-clients";
  routeGroup = "${region}-exit-route";
  router = "${region}-exit-peer";
  routerGroup = "${region}-exit-router";
in {
  peers.${router} = exit.peer;

  groups = {
    ${clientGroup}.name = clientGroup;

    ${routerGroup} = {
      name = routerGroup;
      peers = [router];
    };

    ${routeGroup} = {
      name = routeGroup;
      peers = [];
    };
  };

  policies = {
    ${region} = {
      name = "${region} exit access";
      rules = [
        {
          name = "${region} exit access";
          protocol = "all";
          sources = [clientGroup];
          destinations = [routeGroup];
        }
      ];
    };

    "${region}-router" = {
      name = "${region} exit router reachability";
      rules = [
        {
          name = "${region} exit router reachability";
          protocol = "icmp";
          bidirectional = true;
          sources = [clientGroup];
          destinations = [routerGroup];
        }
      ];
    };
  };

  routes.${region} = {
    description = "${region} exit";
    inherit (exit.route) network;
    inherit (exit) skipAutoApply;
    peer = router;
    groups = [clientGroup];
    accessControlGroups = [routeGroup];
  };
}
