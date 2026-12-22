{
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["tjswysqh-afk/zellij-provider"];
      plugin_settings."tjswysqh-afk/zellij-provider" = {
        show_kill_actions = true;
      };
    };
  };
}
