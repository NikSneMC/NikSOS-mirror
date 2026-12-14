{
  den.aspects.seahorse = {
    desktopRules.window = [
      {
        matches = [{appId = "org.gnome.seahorse.*";}];
        private = true;
      }
    ];

    os = {
      programs.seahorse.enable = true;
    };
  };
}
