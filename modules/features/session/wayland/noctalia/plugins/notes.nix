{
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["noctalia/notes"];
      plugin_settings."noctalia/notes" = {
        panel_position = "center";
      };
    };
  };
}
