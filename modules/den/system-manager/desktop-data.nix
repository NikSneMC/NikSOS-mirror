{
  config,
  lib,
  ...
}: {
  xdg.icons.enable = lib.mkOverride 1100 false;
  xdg.menus.enable = lib.mkOverride 1100 false;
  xdg.mime.enable = lib.mkOverride 1100 false;

  home-manager.sharedModules = lib.mkIf (config.fonts.packages != []) [
    {
      home.packages = config.fonts.packages;
      fonts.fontconfig.enable = true;
    }
  ];
}
