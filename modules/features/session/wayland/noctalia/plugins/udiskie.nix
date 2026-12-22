{lib, ...}: let
  inherit (lib) mkOrder;
in {
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["aristides/udiskie"];
      widget.udiskie = {
        type = "aristides/udiskie:status";
        hide_when_empty = true;
      };
      bar.main.end = mkOrder 850 ["udiskie"];
      plugin_settings."aristides/udiskie" = {
        manager_open_near_click = true;
        manager_placement = "attached";
      };
    };
  };
}
