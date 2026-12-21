{
  config,
  lib,
  nixosModulesPath,
  pkgs,
  ...
}: let
  cfg = config.documentation.man;
  manConf = "/etc/niksos/man_db.conf";
in {
  disabledModules = [
    "${nixosModulesPath}/misc/assertions.nix"
    "${nixosModulesPath}/config/system-path.nix"
    "${nixosModulesPath}/system/etc/etc.nix"
  ];

  config = lib.mkMerge [
    {documentation.man.cache.generateAtRuntime = lib.mkDefault false;}
    (lib.mkIf cfg.man-db.enable {
      assertions = [
        {
          assertion = !cfg.cache.generateAtRuntime;
          message = "System Manager builds the Nix manual-page cache without replacing the parent OS's mandb service.";
        }
      ];

      environment.etc."man_db.conf".enable = false;
      environment.etc."niksos/man_db.conf".text =
        lib.replaceStrings
        ["/run/current-system/sw"]
        ["/run/system-manager/sw"]
        config.environment.etc."man_db.conf".text;

      environment.systemPackages = [
        (lib.hiPrio (pkgs.writeShellScriptBin "man" ''
          exec ${cfg.man-db.package}/bin/man -C ${manConf} "$@"
        ''))
      ];
    })
  ];
}
