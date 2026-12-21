{den, ...}: let
  inherit (den.lib.niksos) argv;
in {
  den.aspects.thunderbird = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "thunderbird";}];
          workspace = 4;
          private = true;
        }
      ];

      binds = {
        "Mod+Shift+M" = {
          description = "Launch mail client";
          command = argv "thunderbird";
        };
      };
    };

    homeManager = {
      programs.thunderbird = {
        enable = true;
        profiles.main = {
          isDefault = true;
        };
      };

      catppuccin.thunderbird.profile = "main";
    };
  };
}
