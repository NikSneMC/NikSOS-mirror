{den, ...}: let
  inherit (builtins) elem filter map;
in {
  den.aspects.builder = {host, ...}: {
    includes = with den.aspects; [
      openssh-hardened
    ];

    os = {
      pkgs,
      sshHostIdentities,
      ...
    }: let
      inherit (builtins) concatStringsSep;

      sshOpts = concatStringsSep "," [
        "command=\"nix-daemon --stdio\""
        "no-agent-forwarding"
        "no-port-forwarding"
        "no-pty"
        "no-user-rc"
        "no-X11-forwarding"
      ];
    in {
      nix.settings = {
        allowed-users = ["builder"];
        trusted-users = ["builder"];
      };

      users = {
        groups.builder = {};
        users.builder = {
          shell = pkgs.bash;
          isSystemUser = true;
          createHome = true;
          group = "builder";
          home = "/var/empty";
          openssh.authorizedKeys.keys =
            sshHostIdentities
            |> filter (h: h.scope == host.inventoryScope && elem h.name host.builder.clients)
            |> map (h: ''${sshOpts} ${h.hostKey}'');
        };
      };
    };
  };
}
