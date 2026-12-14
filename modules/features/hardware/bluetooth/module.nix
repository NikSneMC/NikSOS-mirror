{
  den.aspects.bluetooth = {
    desktopRules.window = [
      {
        matches = [{appId = ".blueman-manager-wrapped";}];
        floating = true;
        private = true;
      }
    ];

    os = {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    };
  };
}
