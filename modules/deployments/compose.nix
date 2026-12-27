{
  sites,
  exportCredential ? (_: _: throw "No credential export adapter selected"),
}: {
  den,
  lib,
  ...
}: let
  inherit (builtins) all attrNames attrValues concatMap elem filter length map mapAttrs;
  inherit (lib) assertMsg genAttrs mapAttrsToList mergeAttrsList optional optionals toLower unique;
  inherit (den.lib.policy) include;

  distinct = values: length values == length (unique values);
  members = sites |> attrValues |> concatMap (site: site.members);
  domains = sites |> attrValues |> concatMap (site: site.components) |> concatMap (component: component.domains or []) |> map toLower;

  compose = name: site: let
    inherit (site) components members;
    system = site.system or "x86_64-linux";
    readers = site.managementClients or [];
    targets = concatMap (component: component.targets or []) components;
    policyName = "deployment-roles-${name}";
    context = {inherit den lib name system;};
    bindings = components |> filter (c: c ? bind) |> map (c: c.bind context);
    exports = map (component: component.exports or {}) components;

    select = {
      host,
      deployment,
      ...
    }: let
      on = target: aspect: needs:
        optional (host.name == target) (include {
          includes = [aspect];
          deploymentSecrets = needs |> filter (key: key ? age) |> map (key: key.age);
        });
    in
      optionals (deployment.name == name) (concatMap (bind: bind {inherit host on;}) bindings);
  in
    assert assertMsg (all (target: elem target members) targets) "${name}: component assigned outside deployment membership";
    assert assertMsg (all (reader: !(elem reader members)) readers) "${name}: management client overlaps deployment membership";
    assert assertMsg (distinct (concatMap attrNames exports)) "${name}: duplicate credential output"; {
      den = {
        hosts.${system} =
          genAttrs members (_: {inventoryScope = name;})
          // genAttrs readers (_: {visibleInventoryScopes = [name];});

        policies.${policyName} = select;
        schema.host.includes = [den.policies.${policyName}];

        deployments.${name} = {
          inherit system;
          agenixExports = mergeAttrsList exports |> mapAttrs (_: exportCredential name);
          aspect = _: {
            includes = components |> filter (c: c ? provision) |> map (c: c.provision context);
          };
        };
      };
    };
in
  assert assertMsg (distinct members) "A host can belong to only one deployment";
  assert assertMsg (distinct domains) "Deployment endpoints must have distinct hostnames"; {
    imports = mapAttrsToList compose sites;
  }
