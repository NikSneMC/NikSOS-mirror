{den, ...}: let
  inherit (den.lib.niksos) argv mkScratchpadBind;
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
            command = argv "pavucontrol";
          };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.pavucontrol];
    };
  };
}
