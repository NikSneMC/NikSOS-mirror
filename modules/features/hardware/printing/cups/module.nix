{inputs, ...}: {
  den.aspects.cups = {
    systemManager = {
      imports = with inputs.system-manager.inputs; [
        ../../../../den/system-manager/cups.nix
        "${nixpkgs}/nixos/modules/services/hardware/sane.nix"
        "${nixpkgs}/nixos/modules/services/x11/colord.nix"
      ];
    };

    os = {pkgs, ...}: {
      hardware.sane.enable = true;

      services.printing = {
        enable = true;
        drivers = with pkgs; [
          hplipWithPlugin
          samsung-unified-linux-driver
          epson-escpr
          canon-cups-ufr2
        ];
      };
    };
  };
}
