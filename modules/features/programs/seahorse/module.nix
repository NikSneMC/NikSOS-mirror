{
  den.aspects.seahorse = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "org.gnome.seahorse.*";}];
          private = true;
        }
      ];
    };

    os = {
      programs.seahorse.enable = true;
    };
  };
}
