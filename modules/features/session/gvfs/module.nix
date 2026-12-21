{inputs, ...}: {
  den.aspects.gvfs = {
    systemManager = {
      imports = with inputs.system-manager.inputs; [
        "${nixpkgs}/nixos/modules/services/desktops/gvfs.nix"
        ../../../den/system-manager/udisks.nix
      ];
    };

    os = {
      services.gvfs.enable = true;
    };
  };
}
