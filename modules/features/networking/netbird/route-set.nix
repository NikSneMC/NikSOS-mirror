let
  inherit (builtins) mapAttrs;
in
  {lib}: {
    ref,
    utils,
  }: set: let
    inherit (set) provider;
    peerId = name: ref.data.netbird_peer.${name}.id;
    groupId = name:
      if name == "all-devices"
      then ref.data.netbird_group.all-devices.id
      else ref.netbird_group.${name}.id;
    renderRule = rule:
      {
        inherit (rule) name protocol bidirectional;
        action = "accept";
        enabled = true;
        sources = map groupId rule.sources;
        destinations = map groupId rule.destinations;
      }
      // lib.optionalAttrs (rule.ports != []) {inherit (rule) ports;};
  in {
    data.netbird_peer = mapAttrs (_: name: {inherit name provider;}) set.peers;
    resource = {
      netbird_group =
        mapAttrs (_: group: let
          members =
            if group.managedPeers != null
            then map (id: ref.netbird_peer.${id}.id) group.managedPeers
            else if group.peers != null
            then map peerId group.peers
            else null;
        in
          {
            inherit (group) name;
            inherit provider;
          }
          // (
            if members == null
            then {}
            else {
              peers =
                members
                |> lib.concatMapStringsSep ", " (id: id |> toString |> utils.rb)
                |> (ids: "[${ids}]")
                |> utils.ab
                |> utils.sort;
            }
          ))
        set.groups;
      netbird_policy =
        mapAttrs (_: policy: {
          inherit (policy) name;
          inherit provider;
          enabled = true;
          rule = map renderRule policy.rules;
        })
        (set.policies or {})
        // mapAttrs (_: policy: {
          inherit (policy) name;
          inherit provider;
          enabled = true;
          rule = [
            {
              name = policy.ruleName;
              action = "accept";
              enabled = true;
              bidirectional = true;
              protocol = "icmp";
              sources = map groupId policy.sources;
              destinations = map groupId policy.destinations;
            }
          ];
        })
        set.pingPolicies;
      netbird_route =
        mapAttrs (name: route:
          {
            inherit (route) description network;
            inherit provider;
            network_id = name;
            peer = peerId route.peer;
            groups = map groupId route.groups;
            enabled = true;
            masquerade = true;
            skip_auto_apply = route.skipAutoApply;
          }
          // lib.optionalAttrs (route.accessControlGroups != []) {
            access_control_groups = map groupId route.accessControlGroups;
          })
        set.routes;
    };
  }
