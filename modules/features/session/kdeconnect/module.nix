{
  den.aspects.kdeconnect = {
    desktopRules.window = [
      {
        matches = [{appId = "org.kde.kdeconnect.*";}];
        private = true;
      }
    ];

    os = {
      programs.kdeconnect.enable = true;
    };

    homeManager.services.kdeconnect = {
      enable = true;
      indicator = true;
    };
  };
}
