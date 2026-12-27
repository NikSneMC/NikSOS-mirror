{lib, ...}: let
  inherit (builtins) attrNames isString match;
  inherit (lib) hasPrefix types;

  secretRef = types.addCheck types.attrs (ref:
    (attrNames ref == ["age"] && isString ref.age && match "[a-zA-Z0-9_-][a-zA-Z0-9._-]*" ref.age != null)
    || (attrNames ref == ["file"] && isString ref.file && hasPrefix "/" ref.file));
in {
  den = {
    attributes.deploymentSecrets = {
      description = "Logical secret names emitted by selected deployment capabilities";
      type = types.strMatching "[a-zA-Z0-9_-][a-zA-Z0-9._-]*";
    };

    lib.niksos = {
      inherit secretRef;
      withSecrets = import ./bindings.nix;
    };
  };
}
