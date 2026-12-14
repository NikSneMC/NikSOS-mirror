{den, ...}: let
  inherit (den.lib.niksos) mkScratchpadBind;
in {
  den.aspects.nwg-displays = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "nwg-displays";}];
          floating = true;
        }
      ];
      binds = {
        "Mod+Ctrl+M" =
          mkScratchpadBind {
            field = "appId";
            value = "nwg-displays";
          } {
            description = "Toggle monitor configuration menu";
            command = ["nwg-displays"];
          };
      };
    };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.nwg-displays];
    };
  };
}
