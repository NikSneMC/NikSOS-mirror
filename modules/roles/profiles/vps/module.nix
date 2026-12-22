{den, ...}: {
  den.aspects.vps = {
    includes = with den.aspects; [
      minimal
      hardened-kernel
      openssh-hardened
    ];

    os = {modulesPath, ...}: {
      imports = [
        "${modulesPath}/profiles/qemu-guest.nix"
      ];

      services.qemuGuest.enable = true;
    };
  };
}
