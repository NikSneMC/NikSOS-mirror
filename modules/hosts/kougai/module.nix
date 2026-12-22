{
  den,
  inputs,
  ...
}: {
  den.aspects.kougai = {
    includes = with den.aspects; [vps gateway];

    os = {
      imports = [
        inputs.disko.nixosModules.disko
        ./disks/root.nix
      ];

      boot.loader.grub.enable = true;

      networking.useDHCP = false;
      system.stateVersion = "26.11";
    };
  };
}
