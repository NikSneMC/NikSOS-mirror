bindings: render: {
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (builtins) attrValues filter mapAttrs;
  required = map (binding: binding.age) (filter (binding: binding ? age) (attrValues bindings));
  paths =
    mapAttrs (_: binding:
      if binding ? age
      then config.age.secrets.${binding.age}.path
      else binding.file)
    bindings;
in {
  config = lib.mkMerge [
    (render {inherit config lib pkgs paths;})
    (lib.optionalAttrs (required != []) {niksos.requiredAgenixSecrets = required;})
  ];
}
