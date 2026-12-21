{inputs, ...}: {
  den.aspects.graphics = {
    os = {pkgs, ...}: {
      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          libva
          libva-vdpau-driver
          libvdpau-va-gl
        ];
      };
    };

    nixos = {pkgs, ...}: {
      hardware.graphics = {
        enable32Bit = true;
        extraPackages32 = with pkgs.pkgsi686Linux; [
          libva-vdpau-driver
          libvdpau-va-gl
        ];
      };
    };

    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/hardware/graphics.nix"];
    };
  };
}
