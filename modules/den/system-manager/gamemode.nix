{
  config,
  lib,
  nixosModulesPath,
  ...
}: let
  inherit (lib) mkMerge mkDefault mkIf;
  cfg = config.programs.gamemode;
in {
  imports = ["${nixosModulesPath}/programs/gamemode.nix"];

  config = mkMerge [
    {programs.gamemode.enableRenice = mkDefault false;}
    (mkIf cfg.enable {
      environment.etc."gamemode.ini".enable = false;
      services.dbus.packages = [cfg.package];
      home-manager.sharedModules = [
        {xdg.configFile."gamemode.ini".source = config.environment.etc."gamemode.ini".source;}
      ];
    })
  ];
}
