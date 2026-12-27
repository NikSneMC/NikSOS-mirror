{
  assets,
  den,
  inputs,
  ...
}: let
  niksos-logo = "${assets}/niksos/niksos100.png";
in {
  flake-file.inputs = {
    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs = {
        flake-compat.follows = "flake-compat";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  den.aspects.boot = {
    includes = with den.aspects; [boot.cachyos];

    provides.cachyos = {
      os = {
        lib,
        pkgs,
        ...
      }: let
        inherit (lib) mkDefault;
      in {
        nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];

        niksos.caches."cache.lantian.pub/lantian" = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
        boot.kernelPackages = mkDefault pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto;
      };
    };

    os = {lib, ...}: let
      inherit (lib) mkForce;
    in {
      boot = {
        initrd.supportedFilesystems = ["fat32" "ext4" "btrfs" "ntfs"];

        binfmt.emulatedSystems = ["aarch64-linux"];

        consoleLogLevel = 3;
        kernelParams = [
          # "quiet"
          "systemd.show_status=auto"
          "rd.udev.log_level=3"
        ];

        loader = {
          grub = {
            enable = true;
            extraFiles."theme/logo.png" = mkForce niksos-logo;
            configurationLimit = 25;
          };
          timeout = 3;
        };
      };
    };
  };
}
