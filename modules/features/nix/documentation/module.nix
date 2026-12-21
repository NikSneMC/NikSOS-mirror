{inputs, ...}: {
  den.aspects.documentation = {
    systemManager = {
      imports = [
        "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/misc/documentation.nix"
        ../../../den/system-manager/documentation.nix
      ];
    };

    os = {
      documentation = {
        doc.enable = false;
        info.enable = false;
        nixos.enable = false;

        man = {
          enable = true;
          cache.enable = true;
          mandoc.enable = false;
        };
      };
    };
  };
}
