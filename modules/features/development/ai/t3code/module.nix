{den, ...}: let
  inherit (den.lib.niksos) argv;
in {
  den.aspects.t3code = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "t3code";}];
          workspace = 1;
        }
      ];

      binds = {
        "Mod+C" = {
          description = "Launch vibecode app";
          command = argv "t3code";
        };
      };
    };

    homeManager = {
      programs.t3code = {
        enable = true;
      };
    };

    provides.server = {
      homeManager = {
        programs.t3code.server = {
          enable = true;
        };
      };
    };
  };
}
