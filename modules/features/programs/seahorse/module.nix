{inputs, ...}: {
  den.aspects.seahorse = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/seahorse.nix"];
    };

    desktop = {
      window_rules = [
        {
          matches = [{appId = "org.gnome.seahorse.*";}];
          private = true;
        }
      ];
    };

    os = {
      programs.seahorse.enable = true;
    };
  };
}
