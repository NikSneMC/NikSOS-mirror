{
  den,
  config,
  lib,
  ...
}: let
  inherit (builtins) mapAttrs;
  inherit (lib) optionalAttrs;
in {
  den.lib.niksos = {
    mkProgramCapability = import ./program-capability.nix {inherit den lib;};
    rankedProviders = {
      providers,
      providerOrder,
      ...
    }:
      providerOrder
      |> map (name: providers.${name});
  };

  den.hosts =
    (let
      inventory = import ./hosts.nix;
    in
      inventory
      // {
        x86_64-linux = removeAttrs inventory.x86_64-linux (lib.optional (!config.niksos.kaseijin.example) "kaseijin");
      })
    |> mapAttrs (
      _:
        mapAttrs (
          _: host:
            host
            // optionalAttrs ((host.class or "") == "systemManager") {
              home-manager.module = den.lib.niksos.systemManagerHomeModule;
            }
        )
    );
}
