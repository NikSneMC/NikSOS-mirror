{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption makeLibraryPath all attrValues;
  inherit (lib.types) listOf path attrsOf str;
in {
  options.system = {
    nssModules = mkOption {
      type = listOf path;
      default = [];
      apply = list: {
        inherit list;
        path = makeLibraryPath list;
      };
      description = "Nix NSS library paths available for explicitly configured services; does not alter the parent search policy.";
    };
    nssDatabases = mkOption {
      type = attrsOf (listOf str);
      default = {};
      description = "NSS database policy is reserved for the parent OS.";
    };
  };

  config.assertions = [
    {
      assertion = all (entries: entries == []) (attrValues config.system.nssDatabases);
      message = "System Manager does not replace the parent OS's /etc/nsswitch.conf.";
    }
  ];
}
