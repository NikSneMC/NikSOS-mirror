{
  den,
  inputs,
  lib,
  ...
}: let
  inherit (builtins) filter baseNameOf attrNames length elemAt;
  inherit (lib) concatMap hasSuffix groupBy filterAttrs mapAttrs removeSuffix;
  inherit (lib.filesystem) listFilesRecursive;

  roots = [../../features ../../roles];

  moduleFiles =
    roots
    |> concatMap listFilesRecursive
    |> filter (file: hasSuffix "/module.nix" (toString file));

  nameOf = file: baseNameOf (removeSuffix "/module.nix" (toString file));

  grouped = groupBy nameOf moduleFiles;

  duplicates = grouped |> filterAttrs (_: files: length files > 1);
in
  if duplicates != {}
  then throw "flake-parts/expose: duplicate feature names, rename one of: ${toString (attrNames duplicates)}"
  else {
    flake = {
      lib = {
        inherit (den.lib.niksos) secretRef netbirdPeers zitadelBootstrap;

        resolveGrants = import ../../den/authorization.nix {inherit lib;};
        composeDeployments = import ../../deployments/compose.nix;
        netbirdDeployment = import ../../deployments/netbird/deployment.nix {inherit lib;};
        zitadelDeployment = import ../../deployments/zitadel/deployment.nix;
        netbirdZitadelProfiles = import ../../deployments/integrations/netbird-zitadel.nix;
        netbirdLocalAccess = import ../../features/networking/netbird/local-access.nix;
        netbirdTopology = import ../../deployments/netbird/topology.nix;
        networkInventory = import ../../features/networking/hosts-file/inventory.nix;
      };

      flakeModules =
        {default = (inputs.import-tree.match ".*/module\\.nix").matchNot ".*/examples/.*" ../../.;}
        // (grouped |> mapAttrs (_: files: elemAt files 0));
    };
  }
