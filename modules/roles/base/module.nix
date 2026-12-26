{den, ...}: {
  den.aspects.base = {
    includes = with den.aspects; [
      fish
      starship
      hosts-file
      nix
      rio.terminfo
      secrets
      theme
    ];
  };
}
