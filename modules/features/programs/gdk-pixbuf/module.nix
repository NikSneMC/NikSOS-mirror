{inputs, ...}: {
  den.aspects.gdk-pixbuf = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/gdk-pixbuf.nix"];
    };

    os = {pkgs, ...}: {
      programs.gdk-pixbuf.modulePackages = [pkgs.librsvg];
    };
  };
}
