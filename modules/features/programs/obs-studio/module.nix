{inputs, ...}: {
  den.aspects.obs-studio = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "com.obsproject.Studio";}];
          workspace = 6;
        }
      ];
    };

    os = {pkgs, ...}: {
      programs.obs-studio = {
        enable = true;
        enableVirtualCamera = false;
        plugins = with pkgs.obs-studio-plugins; [
          wlrobs
          obs-vkcapture
        ];
      };
    };

    homeManager = {
      programs.obs-studio = {
        enable = true;
        plugins = [];
      };
    };

    nixos = {config, ...}: {
      boot = {
        extraModulePackages = [config.boot.kernelPackages.v4l2loopback];

        extraModprobeConfig = ''
          options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
        '';
      };
      security.polkit.enable = true;
    };

    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/obs-studio.nix"];
    };
  };
}
