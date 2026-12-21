{
  den.aspects.gamemode = {
    systemManager = {
      imports = [../../../../den/system-manager/gamemode.nix];
    };

    nixos = {
      programs.gamemode.settings = {
        general.renice = 10;
        gpu = {
          apply_gpu_optimisations = "accept-responsibility";
          gpu_device = 0;
          amd_performance_level = "high";
        };
      };
    };

    os = {pkgs, ...}: {
      programs.gamemode = {
        enable = true;
        settings = {
          custom = {
            start = "${pkgs.libnotify}/bin/notify-send 'GameMode started'";
            end = "${pkgs.libnotify}/bin/notify-send 'GameMode ended'";
          };
        };
      };
    };
  };
}
