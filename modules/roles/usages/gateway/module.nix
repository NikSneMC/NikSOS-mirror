{den, ...}: {
  den.aspects.gateway = {
    includes = with den.aspects; [
      fail2ban
    ];
  };
}
