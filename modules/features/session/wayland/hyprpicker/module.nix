{den, ...}: let
  inherit (den.lib.niksos) argv;
in {
  den.aspects.hyprpicker = {
    desktop = {
      binds = {
        "Mod+Shift+C" = {
          description = "Launch color picker";
          command = argv "hyprpicker" "--autocopy" "--notify" "--lowercase-hex";
        };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.hyprpicker];
    };
  };
}
