{lib, ...}: let
  inherit (lib) mkOrder;
in {
  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      android-tools
      scrcpy
      ffmpeg
      psmisc
      qrencode
    ];

    programs.noctalia.settings = {
      plugins.enabled = ["demencia89/androidconnect"];
      widget.android_connect = {
        type = "demencia89/androidconnect:bar";
      };
      bar.main.end = mkOrder 950 ["android_connect"];
    };
  };
}
