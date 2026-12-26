{den, ...}: {
  den.aspects.minimal = {
    includes = with den.aspects; [
      base
    ];

    os = {modulesPath, ...}: {
      imports = ["${modulesPath}/profiles/minimal.nix"];
    };
  };
}
