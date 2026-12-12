{
  den.aspects.ayugram = {
    desktopBinds."Mod+Shift+T" = {
      description = "Launch Telegram";
      command = ["AyuGram"];
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.ayugram-desktop];
    };
  };
}
