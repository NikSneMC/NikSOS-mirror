{den, ...}: let
  inherit (den.lib.niksos) mkScratchpadBind;
in {
  den.aspects.pavucontrol = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "org.pulseaudio.pavucontrol";}];
          floating = true;
          private = true;
        }
      ];

      binds = {
        "Mod+Ctrl+V" =
          mkScratchpadBind {
            field = "appId";
            value = "org.pulseaudio.pavucontrol";
          } {
            description = "Toggle volume menu";
            command = ["pavucontrol"];
          };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.pavucontrol];
    };
  };
}
