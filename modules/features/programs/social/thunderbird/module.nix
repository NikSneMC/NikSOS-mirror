{
  den.aspects.thunderbird = {
    desktopBinds."Mod+Shift+M" = {
      description = "Launch mail client";
      command = ["thunderbird"];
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
