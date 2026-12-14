{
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
        enableVirtualCamera = true;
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
  };
}
