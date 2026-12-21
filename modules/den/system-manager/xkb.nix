{
  config,
  lib,
  nixosModulesPath,
  pkgs,
  utils,
  ...
}: let
  inherit (lib) mkDefault;
  upstream = import "${nixosModulesPath}/services/x11/xserver.nix" {inherit config lib pkgs utils;};
  inherit (config.services.xserver) xkb;
in {
  options.services.xserver = {inherit (upstream.options.services.xserver) xkb;};

  config.services.xserver.xkb.options = mkDefault "";

  config.environment.sessionVariables = {
    XKB_DEFAULT_LAYOUT = mkDefault xkb.layout;
    XKB_DEFAULT_VARIANT = mkDefault xkb.variant;
    XKB_DEFAULT_MODEL = mkDefault xkb.model;
    XKB_DEFAULT_OPTIONS = mkDefault xkb.options;
    XKB_CONFIG_ROOT = mkDefault "${pkgs.xkeyboard_config}/share/X11/xkb";
  };
}
