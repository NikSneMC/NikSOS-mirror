{
  den,
  inputs,
  ...
}: {
  den.aspects.kounai = {
    includes = with den.aspects; [vps gateway];

    os = {
      imports = [
        inputs.disko.nixosModules.disko
        ./disks/root.nix
      ];

      boot.loader = {
        systemd-boot.enable = true;
        efi.efiSysMountPoint = "/boot/efi";
      };

      networking.interfaces.enp3s0.useDHCP = true;
      system.stateVersion = "26.11";
    };
  };
}
