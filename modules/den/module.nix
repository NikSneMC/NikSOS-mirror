{
  den,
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
    import ./hosts.nix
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
