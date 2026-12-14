{
  den.aspects.kdeconnect = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "org.kde.kdeconnect.*";}];
          private = true;
        }
      ];
    };

    os = {
      programs.kdeconnect.enable = true;
    };

    homeManager.services.kdeconnect = {
      enable = true;
      indicator = true;
    };
  };
}
