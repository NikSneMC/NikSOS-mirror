{den, ...}: let
  inherit (den.lib.niksos) argv;
in {
  den.aspects.ayugram = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "com.ayugram.desktop";}];
          workspace = 4;
          private = true;
        }
        {
          matches = [
            {
              appId = "com.ayugram.desktop";
              title = "Mini App: .*";
            }
          ];
          floating = true;
        }
      ];

      binds = {
        "Mod+Shift+T" = {
          description = "Launch Telegram";
          command = argv "AyuGram";
        };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.ayugram-desktop];
    };
  };
}
