{
  den,
  inputs,
  lib,
  ...
}: let
  inherit (builtins) concatStringsSep;
  inherit (lib) removePrefix mapAttrsToList;
in {
  den.aspects.nakama = {
    includes = with den.aspects; [
      workstation
      netbird-client.ui
      entertainment
      amnezia.scratchpad
      noctalia.plugins
      noctalia.twoFactor
      laptop
      amd
      fuerteboote
      hibernation
      howdy
      razer
      # builders
      niri
      obs-studio
      cli-proxy-api
      virt-manager
      network-manager.no-wait-online
    ];

    os = {
      config,
      pkgs,
      ...
    }: let
      utils = import "${pkgs.path}/nixos/lib/utils.nix" {
        inherit config lib pkgs;
      };
      inherit (utils) escapeSystemdPath;
    in {
      users.users.niksne.extraGroups = [config.services.netbird.clients.netbird.user.group];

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
      };

      zramSwap.enable = true;

      theme = {
        flavor = "mocha";
        accent = "blue";
      };

      services = let
        irCamera = "/dev/v4l/by-path/pci-0000:65:00.4-usb-0:1:1.2-video-index0";
      in {
        howdy.settings = {
          video = {
            device_path = irCamera;
            certainty = 3.5;
            timeout = 4;
            frame_width = 640;
            frame_height = 360;
            device_fps = 30;
            force_mjpeg = false;
            dark_threshold = 90;
          };
        };
        linux-enable-ir-emitter.device =
          escapeSystemdPath irCamera
          |> removePrefix "dev-";

        fstrim.enable = true;

        displayManager = {
          defaultSession = "niri";
          noctalia-greeter.settings = {
            auth.allow_empty_password = true;
            output.scales =
              {
                "eDP-1" = 1.5;
              }
              |> mapAttrsToList (output: scale: "${output}:${toString scale}")
              |> concatStringsSep ";";
          };
        };
      };

      nixpkgs.hostPlatform = "x86_64-linux";
      system.stateVersion = "24.05";
    };
  };
}
