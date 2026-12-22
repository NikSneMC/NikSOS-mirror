{lib, ...}: let
  inherit (lib) mkOrder;
in {
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["mhdomer/kumacat"];
      widget.catwalk = {
        type = "mhdomer/kumacat:kumacat";
      };
      bar.main.center = mkOrder 500 ["catwalk"];
      plugin_settings."mhdomer/kumacat" = {
        cat_color = "on_surface_variant";
        cat_color_mode = "custom";
        show_metric_percent = true;
      };
    };
  };
}
