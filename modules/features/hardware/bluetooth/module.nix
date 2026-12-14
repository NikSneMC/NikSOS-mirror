{
  den.aspects.bluetooth = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = ".blueman-manager-wrapped";}];
          floating = true;
          private = true;
        }
      ];
    };

    os = {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    };
  };
}
