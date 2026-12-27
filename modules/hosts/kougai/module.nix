{
  den,
  inputs,
  ...
}: {
  den.aspects.kougai = {
    includes = with den.aspects; [
      vps
      gateway
      netbird-client
    ];

    os = {
      imports = [
        inputs.disko.nixosModules.disko
        ./disks/root.nix
      ];

      boot.loader.grub.enable = true;

      networking.useDHCP = false;
      system.stateVersion = "27.05";
    };
  };
}
