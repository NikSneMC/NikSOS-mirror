{den, ...}: {
  den.aspects.stationary = {
    includes = with den.aspects; [
      backlight
      boot
      kanata
      openssh-hardened
      plymouth
    ];
  };
}
