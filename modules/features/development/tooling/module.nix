{den, ...}: {
  den.aspects.development = {
    includes = with den.aspects; [
      bun
      cargo
      cargo-binstall
      dbdelve
      direnv
      gcc
      gnumake
      java
      nodejs
      pnpm
      python
      rust
      uv
    ];
  };
}
