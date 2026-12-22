{
  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [fzf];

    programs.noctalia.settings = {
      plugins.enabled = ["nightwatch75/file-search"];
      plugin_settings."nightwatch75/file-search" = {
        exclude_dirs = "node_modules, target";
        panel_open_near_click = false;
        panel_placement = "floating";
        panel_position = "center";
      };
    };
  };
}
