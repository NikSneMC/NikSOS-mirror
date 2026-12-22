{den, ...}: {
  den.aspects.gateway = {
    includes = [den.aspects.fail2ban];
  };
}
