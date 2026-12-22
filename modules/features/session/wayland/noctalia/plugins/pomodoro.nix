{lib, ...}: let
  inherit (lib) mkOrder;
in {
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["thepunkoff/pomodoro"];
      widget.pomodoro = {
        type = "thepunkoff/pomodoro:widget";
      };
      bar.main.start = mkOrder 1200 ["pomodoro"];
      plugin_settings."thepunkoff/pomodoro" = {
        panel_placement = "floating";
        panel_position = "center";
      };
    };
  };
}
