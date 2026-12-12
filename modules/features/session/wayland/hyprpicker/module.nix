{
  den.aspects.hyprpicker = {
    desktopBinds."Mod+Shift+C" = {
      description = "Launch color picker";
      command = ["hyprpicker" "--autocopy" "--notify" "--lowercase-hex"];
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.hyprpicker];
    };
  };
}
