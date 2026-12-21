{inputs, ...}: {
  den.aspects.fish = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/less.nix"];
    };

    os = {
      programs.less.enable = true;
    };

    nixos = {pkgs, ...}: {
      environment.pathsToLink = ["/share/fish"];

      programs.fish.enable = true;

      users.defaultUserShell = pkgs.fish;
    };

    homeManager = {
      imports = [
        ./functions
      ];

      programs.fish = {
        enable = true;
        shellInit =
          # fish
          ''
            fish_vi_key_bindings
          '';
        functions.fish_greeting.body = '''';
      };
    };
  };
}
