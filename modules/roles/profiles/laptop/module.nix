{den, ...}: {
  den.aspects.laptop = {
    includes = with den.aspects; [
      stationary
      fwupd
      bluetooth
      power
    ];
  };
}
