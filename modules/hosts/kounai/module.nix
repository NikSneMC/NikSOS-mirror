{
  den,
  inputs,
  ...
}: {
  den.aspects.kounai = {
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

      boot = {
        initrd.availableKernelModules = ["virtio_pci" "virtio_blk"];
        loader.grub.enable = true;
      };

      networking = {
        usePredictableInterfaceNames = false;
        useDHCP = false;
      };

      system.stateVersion = "27.05";
    };
  };
}
