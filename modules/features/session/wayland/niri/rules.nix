{config, ...}: let
  inherit (config.theme) colors;
in {
  programs.niri.settings = {
    window-rules = [
      {
        geometry-corner-radius = let
          radius = 12.;
        in {
          bottom-left = radius;
          bottom-right = radius;
          top-left = radius;
          top-right = radius;
        };
        clip-to-geometry = true;
        open-maximized = true;
        on-xdg-activate = "set-urgent";
      }
      {
        matches = [
          {is-focused = true;}
        ];
        opacity = 0.99;
      }
      {
        matches = [
          {is-focused = false;}
        ];
        opacity = 0.95;
      }
      {
        matches = [
          {is-window-cast-target = true;}
        ];
        border = {
          active.color = "#${colors.red}";
          inactive.color = "#${colors.maroon}";
          urgent.color = "#${colors.peach}";
        };
        tab-indicator = {
          active.color = "#${colors.red}";
          inactive.color = "#${colors.maroon}";
          urgent.color = "#${colors.peach}";
        };
      }
    ];
  };
}
