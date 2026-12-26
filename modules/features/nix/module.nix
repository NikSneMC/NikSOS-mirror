{den, ...}: {
  den.aspects.nix = {
    includes = with den.aspects; [
      caches
      comma
      nh
      nix-settings
      nixpkgs-config
    ];

    provides.full = {
      includes = with den.aspects; [
        nix
        documentation
        iets
        nix-ld
      ];
    };
  };
}
