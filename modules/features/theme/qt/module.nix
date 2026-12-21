{
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkForce;
in {
  den.aspects.qt = {
    os = {
      qt = {
        enable = true;
        platformTheme = "qt5ct";
        style = "kvantum";
      };

      environment.variables = {
        QT_QPA_PLATFORMTHEME = mkForce "qt5ct:qt6ct";
      };
    };

    homeManager = {
      qt = let
        Appearance = {
          style = "kvantum";
          standard_dialogs = "xdgdesktopportal";
        };
      in {
        enable = true;
        platformTheme.name = "qtct";
        style.name = "kvantum";

        qt5ctSettings = {inherit Appearance;};
        qt6ctSettings = {inherit Appearance;};
      };

      catppuccin = {
        kvantum.enable = true;
        qt5ct.enable = true;
      };
    };

    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/config/qt.nix"];
    };
  };
}
