{den, ...}: let
  inherit (den.lib.niksos) mkScratchpadBind;
in {
  den.aspects.nwg-displays = {
    desktopRules.window = [
      {
        matches = [{appId = "nwg-displays";}];
        floating = true;
      }
    ];

    desktopBinds."Mod+Ctrl+M" =
      mkScratchpadBind {
        field = "appId";
        value = "nwg-displays";
      } {
        description = "Toggle monitor configuration menu";
        command = ["nwg-displays"];
      };

    homeManager = {pkgs, ...}: {
      home.packages = [pkgs.nwg-displays];
    };
  };
}
