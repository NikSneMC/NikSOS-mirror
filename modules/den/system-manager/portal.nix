{
  config,
  lib,
  nixosModulesPath,
  ...
}: let
  inherit (lib) mkIf concatMapAttrs optionalAttrs optionalString;
  cfg = config.xdg.portal;
in {
  imports = ["${nixosModulesPath}/config/xdg/portal.nix"];

  config = mkIf cfg.enable {
    environment.etc =
      concatMapAttrs (
        desktop: conf:
          optionalAttrs (conf != {}) {
            "xdg/xdg-desktop-portal/${optionalString (desktop != "common") "${desktop}-"}portals.conf".enable = false;
          }
      )
      cfg.config;

    home-manager.sharedModules = [
      {
        xdg.portal = {
          inherit (cfg) enable config configPackages extraPortals xdgOpenUsePortal;
        };
      }
    ];
  };
}
