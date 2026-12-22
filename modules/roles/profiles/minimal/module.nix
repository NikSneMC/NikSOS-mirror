{den, ...}: {
  den.aspects.minimal = {
    includes = with den.aspects; [
      starship
    ];

    os = {modulesPath, ...}: {
      imports = ["${modulesPath}/profiles/minimal.nix"];
    };
  };
}
