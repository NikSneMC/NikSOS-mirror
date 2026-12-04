{den, ...}: {
  den.aspects.laptop = {
    includes = with den.aspects; [
      fwupd
      bluetooth
      power
    ];
  };
}
