{
  interface,
  bindings,
}: {
  os = {
    config,
    lib,
    ...
  }: let
    inherit (builtins) attrValues head length map match toString;
    inherit (lib) assertMsg concatMapStringsSep concatStringsSep optionalString unique;

    clients = attrValues config.services.netbird.clients;
    client = head clients;
    uidFor = name: let
      user = config.users.users.${name} or {};
    in
      assert assertMsg ((user.isNormalUser or false) && (user.uid or null) != null && user.uid > 0) "NetBird local access requires a normal user with a fixed non-root UID: ${name}";
        user.uid;
    uids = map (binding: uidFor binding.localUser) bindings;
    render = uid: {
      destination,
      protocol,
      ports,
    }: let
      transport =
        if ports != []
        then " ${protocol} dport { ${concatStringsSep ", " (map toString ports)} }"
        else optionalString (protocol != "all") " meta l4proto ${protocol}";
    in
      assert assertMsg (match "[0-9.]+(/[0-9]+)?" destination != null && builtins.elem protocol ["all" "tcp" "udp" "icmp"]) "Invalid NetBird local rule"; ''meta skuid ${toString uid} ip daddr ${destination}${transport} accept'';
    renderBinding = binding: concatMapStringsSep "\n" (render (uidFor binding.localUser)) binding.rules;
  in {
    assertions = [
      {
        assertion = length clients == 1 && client.interface == interface && match "[a-zA-Z0-9_.-]+" interface != null;
        message = "NetBird local access requires one matching client interface";
      }
      {
        assertion = length uids == length (unique uids);
        message = "NetBird local grants require distinct UIDs";
      }
    ];
    networking.nftables = {
      enable = true;
      tables.netbird_local_access = {
        family = "inet";
        content = ''
          chain output {
            type filter hook output priority filter + 10; policy accept;
            oifname "${interface}" jump local_grants
          }
          chain local_grants {
            ${concatMapStringsSep "\n" renderBinding bindings}
            drop
          }
          chain forward {
            type filter hook forward priority filter + 10; policy accept;
            oifname "${interface}" drop
          }
        '';
      };
    };

    systemd.services = lib.genAttrs (map (c: c.service.name) clients) (_: {
      after = ["nftables.service"];
      bindsTo = ["nftables.service"];
    });
  };
}
