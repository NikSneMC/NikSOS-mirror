{
  den.aspects.ddcutil = {
    nixos = {
      hardware.i2c.enable = true;
    };

    os = {pkgs, ...}: {
      environment.systemPackages = [pkgs.ddcutil];
    };
  };
}
