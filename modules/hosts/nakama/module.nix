{
  den,
  inputs,
  lib,
  ...
}: let
  inherit (builtins) concatStringsSep;
  inherit (lib) mapAttrsToList;
in {
  den.aspects.nakama = {
    includes = with den.aspects; [
      workstation
      laptop
      amd
      fuerteboote
      hibernation
      razer
      # builders
      niri.workstation
      obs-studio
      cli-proxy-api
      virt-manager
      network-manager.no-wait-online
      # zellij-web
      # filebrowser
    ];

    os = {pkgs, ...}: {
      imports = [
        inputs.disko.nixosModules.disko

        ./hardware-configuration.nix
        ./disks/disks.nix
      ];

      boot = {
        kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-x86_64-v4;

        loader = {
          grub = {
            efiSupport = true;
            device = "nodev";
            gfxmodeEfi = "1920x1200,1920x1080,auto";
          };
          efi = {
            canTouchEfiVariables = true;
            efiSysMountPoint = "/boot";
          };
        };

        kernelParams = [
          "nvme.quirks=2646:501f:no_fua"
        ];
      };

      zramSwap.enable = true;

      theme = {
        flavor = "mocha";
        accent = "blue";
      };

      services = {
        displayManager.defaultSession = "niri";
        fstrim.enable = true;
      };

      services.displayManager.noctalia-greeter.settings.output.scales =
        {
          "eDP-1" = 1.5;
        }
        |> mapAttrsToList (output: scale: "${output}:${toString scale}")
        |> concatStringsSep ";";

      nixpkgs.hostPlatform = "x86_64-linux";
      system.stateVersion = "24.05";
    };
  };
}
