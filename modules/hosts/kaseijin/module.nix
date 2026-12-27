{
  assets,
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption types;
  inherit (den.lib.niksos) mkCapability;
in {
  den = {
    lib.niksos.desktopTheme = mkCapability {
      name = "desktop-theme";

      options = {
        flavor = mkOption {type = types.enum ["mocha" "macchiato" "frappe" "latte"];};
        accent = mkOption {type = types.nonEmptyStr;};
        wallpaper = mkOption {type = types.path;};
      };

      aspect = theme: {homeManager = {inherit theme;};};
    };

    aspects = {
      kaseijin-desktop.includes = with den.batteries; [
        host-aspects
        (den.lib.niksos.desktopTheme {
          instanceName = "night-forest";
          flavor = "mocha";
          accent = "blue";
          wallpaper = "${assets}/wallpapers/night_forest.png";
        })
      ];

      kaseijin = {
        includes = with den.aspects; [
          system-manager-base
          workstation
          niri
        ];

        systemManager = {lib, ...}: let
          inherit (lib) mkForce;
        in {
          system.stateVersion = "24.05";
          nix = {
            enable = true;
            settings = {
              allowed-users = mkForce ["*"];
              trusted-users = mkForce ["root"];
              build-users-group = "nixbld";
              auto-allocate-uids = false;
              use-cgroups = mkForce false;
            };
          };

          programs.nh.clean.enable = mkForce false;
          boot = {
            kernelPackages.kernel.features.ia32Emulation = true;
            binfmt.emulatedSystems = [];
          };

          virtualisation.docker.storageDriver = "overlay2";
          services.displayManager.noctalia-greeter.enable = true;
        };
      };
    };
  };
}
