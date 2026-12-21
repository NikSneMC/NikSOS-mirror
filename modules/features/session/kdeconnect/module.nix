{inputs, ...}: {
  den.aspects.kdeconnect = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/kdeconnect.nix"];
    };

    desktop = {
      window_rules = [
        {
          matches = [{appId = "org.kde.kdeconnect.*";}];
          private = true;
        }
      ];
    };

    os = {
      programs.kdeconnect.enable = true;
    };

    homeManager = {
      services.kdeconnect = {
        enable = true;
        indicator = true;
      };
    };
  };
}
