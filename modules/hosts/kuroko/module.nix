{
  den,
  inputs,
  ...
}: {
  den.aspects.kuroko = {
    includes = with den.aspects; [
      server
      netbird-control-plane
      netbird-client
    ];

    os = {
      imports = [
        inputs.disko.nixosModules.disko
        ./disks/root.nix
        ./hardware-configuration.nix
      ];

      boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };

      system.stateVersion = "27.05";
    };
  };
}
