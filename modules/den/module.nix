{
  den,
  inputs,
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
      providerOrder |> map (name: providers.${name});
  };

  den.hosts =
    import ./hosts.nix
    |> mapAttrs (
      _: hosts:
        hosts
        |> mapAttrs (
          _: host:
            host
            // optionalAttrs ((host.class or "") == "systemManager") {
              home-manager.module = inputs.home-manager.nixosModules.home-manager;
            }
        )
    );
}
