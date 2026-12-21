systemManagerSource: {
  config,
  lib,
  pkgs,
  utils,
  ...
}: let
  inherit (builtins) removeAttrs;
  inherit (lib) mapAttrs' nameValuePair unique foldl' mapAttrsToList mkOption mkIf;
  inherit (lib.types) listOf package;
  sshPath = "${systemManagerSource}/nix/modules/upstream/nixpkgs/programs/ssh.nix";
  ssh = import sshPath {inherit config lib pkgs;};
  inherit (utils.systemdUtils.lib) generateUnits serviceToUnit socketToUnit targetToUnit timerToUnit pathToUnit sliceToUnit;
  cfg = config.systemd.user;
  unitSets = {
    service = serviceToUnit;
    socket = socketToUnit;
    target = targetToUnit;
    timer = timerToUnit;
    path = pathToUnit;
    slice = sliceToUnit;
  };
  mkUnits = suffix: convert:
    mapAttrs' (name: value: nameValuePair "${name}.${suffix}" (convert value)) cfg."${suffix}s";
  inherit (cfg) units;
  packages = unique (config.systemd.packages ++ cfg.packages);
  generated = foldl' (acc: part: acc // part) {} (mapAttrsToList mkUnits unitSets);
in {
  disabledModules = [sshPath];
  imports = [
    (ssh // {options = ssh.options // {systemd.user = removeAttrs ssh.options.systemd.user ["services"];};})
  ];

  options.systemd.user =
    mapAttrs' (suffix: _:
      nameValuePair "${suffix}s" (mkOption {
        type = utils.systemdUtils.types."${suffix}s";
        default = {};
        description = "System Manager declarations for systemd user ${suffix}s.";
      }))
    unitSets
    // {
      units = mkOption {
        type = utils.systemdUtils.types.units;
        default = {};
        description = "Additional systemd user units.";
      };
      packages = mkOption {
        type = listOf package;
        default = [];
        description = "Packages providing systemd user units.";
      };
    };

  config.systemd.user.units = generated;

  config.environment.etc."systemd/user" = mkIf (units != {} || packages != []) {
    source = generateUnits {
      inherit units packages;
      type = "user";
      upstreamUnits = [];
      upstreamWants = [];
    };
  };
}
