{den, ...}: let
  metadata = {
    launchCommand = ["mpv"];
    desktopId = "mpv.desktop";
  };
in {
  den.aspects.mpv = den.lib.niksos.videoPlayer.provider "mpv" {
    provides.audio = den.lib.niksos.audioPlayer.providerAt ["mpv" "audio"] "mpv" {
      includes = with den.aspects; [mpv];
      homeManager = {
        niksos.audioPlayer.providers.mpv = metadata;
      };
    };

    homeManager = {pkgs, ...}: {
      niksos.videoPlayer.providers.mpv = metadata;

      programs.mpv = {
        enable = true;
        defaultProfiles = ["gpu-hq"];
        scripts = with pkgs.mpvScripts; [
          mpris
        ];

        config = {
          save-position-on-quit = true;
        };
      };
    };
  };
}
