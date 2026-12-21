{
  den.aspects.ani-cli = {
    desktop = {
      binds = {
        "Mod+Shift+W" = {
          description = "Launch ani-cli";
          command = ["ani-cli"];
        };
      };
    };

    provides = {
      noctalia-menu = {
        homeManager = {
          programs.ani-cli.useNoctaliaMenu = true;
        };
      };
    };

    homeManager = {
      imports = [./options.nix];

      programs.ani-cli.enable = true;
    };
  };
}
