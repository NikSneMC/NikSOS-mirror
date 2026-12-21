{lib, ...}: let
  inherit (lib) toSentenceCase;
in {
  den.aspects.pointer-cursor = {
    systemManager = {config, ...}: let
      inherit (config.catppuccin) flavor accent sources;
    in {
      environment.systemPackages = [sources.cursors."${flavor}${toSentenceCase accent}"];
    };

    nixos = {
      catppuccin.cursors.enable = true;
    };

    homeManager = {
      catppuccin.cursors.enable = true;

      home.pointerCursor = {
        enable = true;
        size = 24;
      };
    };
  };
}
