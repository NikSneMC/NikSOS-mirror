{lib, ...}: let
  inherit (lib) mkOrder;
in {
  desktop = {
    layer_rules = [
      {
        namespaces = ["noctalia-panel-click-shield" "noctalia-attached-panel"];
        private = true;
      }
    ];
  };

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

  os = {config, ...}: {
    boot = {
      extraModulePackages = [
        config.boot.kernelPackages.v4l2loopback
      ];

      extraModprobeConfig = ''
        options v4l2loopback video_nr=10 card_label="scrcpy-panel" exclusive_caps=0
      '';
    };
  };
}
