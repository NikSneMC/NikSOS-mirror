{
  den,
  lib,
  ...
}: let
  inherit (builtins) map;
in {
  imports = [
    ./services.nix
    ./oidc.nix
    ./scopes.nix
  ];

  den = {
    lib.niksos = {
      mkCapability = import ./capability.nix {inherit lib;};
      mkProgramCapability = import ./program-capability.nix {inherit den lib;};
      rankedProviders = {
        providers,
        providerOrder,
        ...
      }:
        providerOrder
        |> map (name: providers.${name});
    };

    hosts = import ./hosts.nix;
  };
}
