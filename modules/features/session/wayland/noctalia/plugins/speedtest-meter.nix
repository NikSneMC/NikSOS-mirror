{noctalia-panel, ...}: {
  desktop = {
    binds."Mod+Shift+I" = {
      description = "Open Speedtest";
      command = noctalia-panel "nilsonlinux/speedtest-meter" "speedtest";
    };
  };

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [speedtest-cli];

    programs.noctalia.settings = {
      plugins.enabled = ["nilsonlinux/speedtest-meter"];
      plugin_settings."nilsonlinux/speedtest-meter" = {
        speedtest_position = "center";
      };
    };
  };
}
