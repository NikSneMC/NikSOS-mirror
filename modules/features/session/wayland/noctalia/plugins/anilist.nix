{lib, ...}: let
  inherit (lib) mkOrder;
in {
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["cleboost/anilist"];
      widget.anilist = {
        type = "cleboost/anilist:tracker";
      };
      bar.main.start = mkOrder 1100 ["anilist"];
    };
  };
}
