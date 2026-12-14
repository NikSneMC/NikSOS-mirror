{inputs, ...}: {
  den.aspects.qt = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/config/qt.nix"];
    };

    os = {
      qt = {
        enable = true;
        platformTheme = "qt5ct";
        style = "adwaita-dark";
      };
    };

    homeManager = {
      qt = let
        Appearance.standard_dialogs = "xdgdesktopportal";
      in {
        enable = true;
        platformTheme.name = "qtct";
        style.name = "adwaita-dark";

        qt5ctSettings = {inherit Appearance;};
        qt6ctSettings = {inherit Appearance;};
      };

      home.sessionVariables = {
        QT_QPA_PLATFORMTHEME = "qt5ct";
      };

      catppuccin = {
        kvantum.enable = false;
        qt5ct.enable = true;
      };
    };
  };
}
