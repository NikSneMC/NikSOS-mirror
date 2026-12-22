{assets, ...}: {
  den.aspects.accounts = {host, ...}: {
    os = let
      inherit (builtins) attrNames concatMap filter pathExists;
    in {
      services.accounts-daemon.enable = true;

      systemd.tmpfiles.rules =
        host.users
        |> attrNames
        |> filter (username: pathExists (assets + "/users/${username}.png"))
        |> concatMap (username: [
          "f+ /var/lib/AccountsService/users/${username}  0600 root root - [User]\\nIcon=/var/lib/AccountsService/icons/${username}\\n"
          "L+ /var/lib/AccountsService/icons/${username}  - - - - ${assets}/users/${username}.png"
        ]);
    };
  };
}
