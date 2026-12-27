{
  config,
  den,
  inputs,
  lib,
  ...
}: let
  inherit (builtins) mapAttrs;
  inherit (den.lib.policy) instantiate;
  inherit (lib) filterAttrs foldlAttrs;

  deployments = config.den.deployments;
in {
  config = {
    flake-file.inputs.tofunix.url = "gitlab:TECHNOFAB/tofunix?dir=lib";

    den = {
      classes = {
        tofunix = {description = "Typed OpenTofu configuration";};
        tofunix-provider = {description = "OpenTofu provider declarations";};
      };

      schema.deployment.includes = with den.policies; [deployment-to-tofunix];

      policies = {
        deployment-to-tofunix = {deployment, ...}: [
          (instantiate {
            name = "tofunix-${deployment.system}-${deployment.name}";
            class = "tofunix";
            instantiate = {modules, ...}: modules;
            intoAttr = ["tofunixDeploymentModules" deployment.system deployment.name];
          })
          (instantiate {
            name = "tofunix-providers-${deployment.system}-${deployment.name}";
            class = "tofunix-provider";
            instantiate = {modules, ...}: modules;
            intoAttr = ["tofunixDeploymentProviders" deployment.system deployment.name];
          })
        ];
      };
    };

    perSystem = {
      pkgs,
      system,
      ...
    }: let
      mkRoot = import ./root.nix {
        inherit pkgs;
        inherit (inputs) tofunix;
      };

      roots =
        deployments
        |> filterAttrs (_: deployment: deployment.system == system)
        |> mapAttrs (name: deployment:
          mkRoot {
            exports = deployment.agenixExports;
            modules = config.flake.tofunixDeploymentModules.${system}.${name};
            providerModules = config.flake.tofunixDeploymentProviders.${system}.${name};
          });
    in {
      packages =
        roots
        |> foldlAttrs (packages: name: root:
          packages
          // {
            "tofunix-${name}" = root.runner;
            "tofunix-${name}-config" = root.configuration;
          }) {};
      legacyPackages.tofunixRoots = roots;
    };
  };
}
