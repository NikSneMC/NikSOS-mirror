{den, ...}: {
  den.aspects.server = {
    includes = with den.aspects; [
      base
      locale
      openssh-hardened
      security
    ];
  };
}
