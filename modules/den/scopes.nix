{
  den,
  lib,
  ...
}: let
  inherit (den.lib.policy) instantiate resolve pipe;
  inherit (builtins) attrValues concatMap elem filter map removeAttrs;
  inherit (lib) assertMsg mkOption optionals types;

  members = system: attrValues (den.hosts.${system} or {});
  emit = host:
    optionals (host.intoAttr != []) [
      (resolve.to "host" {inherit host;})
      (instantiate host)
    ];
  scopeOf = host:
    if host.inventoryScope == null || den.deployments ? ${host.inventoryScope}
    then host.inventoryScope
    else throw "Host ${host.name} refers to unknown deployment ${host.inventoryScope}";
in {
  options.den.deployments = mkOption {
    default = {};
    type = types.attrsOf (types.submodule ({name, ...}: {
      options = {
        system = mkOption {type = types.str;};
        aspect = mkOption {type = types.raw;};

        agenixExports = mkOption {
          type = types.attrsOf types.raw;
          default = {};
          description = "Applied output names mapped to their resolved Agenix export destinations.";
        };

        name = mkOption {
          type = types.strMatching "[a-zA-Z0-9][a-zA-Z0-9_-]*";
          default = name;
          readOnly = true;
        };

        class = mkOption {
          type = types.str;
          default = "tofunix";
          readOnly = true;
        };
      };
    }));
  };

  config.den = {
    schema = {
      deployment = {
        isEntity = true;

        includes = with den.policies; [deployment-hosts];
      };

      flake-system = {
        excludes = with den.policies; [system-to-os-outputs];

        includes = with den.policies; [independent-hosts system-to-deployments];
      };
    };

    policies = {
      system-to-deployments = {system, ...}:
        den.deployments
        |> attrValues
        |> filter (deployment: assert assertMsg (elem deployment.system den.systems) "Unknown system for deployment ${deployment.name}"; deployment.system == system)
        |> map (deployment: resolve.to "deployment" {deployment = removeAttrs deployment ["agenixExports"];});

      independent-hosts = {system, ...}:
        members system |> filter (host: scopeOf host == null) |> concatMap emit;

      deployment-hosts = {deployment, ...}:
        den.systems |> concatMap members |> filter (host: scopeOf host == deployment.name) |> concatMap emit;
    };

    lib.niksos = {
      discover = den.lib.niksos.discoverWhere (_: true);

      discoverWhere = allow: channel: receiver: let
        sibling = host: host.inventoryScope == receiver.inventoryScope;
      in
        pipe.from channel [
          (
            if receiver.visibleInventoryScopes == []
            then pipe.collect ({host, ...}: sibling host && allow host)
            else pipe.collectAll ({host, ...}: (sibling host || elem host.inventoryScope receiver.visibleInventoryScopes) && allow host)
          )
        ];
    };
  };
}
