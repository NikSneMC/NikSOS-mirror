{lib, ...}: let
  inherit (lib) mkOrder;
in {
  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["noctalia/bongocat"];
      widget.bongo_cat = {
        type = "noctalia/bongocat:cat";
        audio_spectrum = true;
        tappy_mode = true;
        use_mpris_filter = true;
      };
      bar.main.center = mkOrder 1500 ["bongo_cat"];
    };
  };
}
