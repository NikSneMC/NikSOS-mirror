{lib, ...}: let
  inherit (lib) mapAttrsToList;
in {
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["notfinaldev/web-search"];
      plugin_settings."notfinaldev/web-search" = {
        provider = "duckduckgo";
        links =
          {
            GitHub = "https://github.com";
            Codeberg = "https://codeberg.org";
            YouTube = "https://youtube.com";
            Gmail = "https://mail.google.com";
            Reddit = "https://reddit.com";
          }
          |> mapAttrsToList (name: url: "${name}|${url}");
      };
    };
  };
}
