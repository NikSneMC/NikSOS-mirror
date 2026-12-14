{
  den.aspects.ayugram = {
    desktopRules.window = [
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

    desktopBinds."Mod+Shift+T" = {
      description = "Launch Telegram";
      command = ["AyuGram"];
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.ayugram-desktop];
    };
  };
}
