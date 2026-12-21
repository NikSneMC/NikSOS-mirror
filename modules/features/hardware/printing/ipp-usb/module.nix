{inputs, ...}: {
  den.aspects.ipp-usb = {
    systemManager = {
      imports = with inputs.system-manager.inputs; [
        "${nixpkgs}/nixos/modules/services/printing/ipp-usb.nix"
        "${nixpkgs}/nixos/modules/services/hardware/sane.nix"
      ];
    };

    os = {
      services.ipp-usb.enable = true;
    };
  };
}
