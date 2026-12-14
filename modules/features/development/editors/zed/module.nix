{den, ...}: {
  den.aspects.zed = den.lib.niksos.editor.provider "zed" {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "dev.zed.*";}];
          workspace = 1;
        }
      ];
    };

    homeManager = {pkgs, ...}: {
      imports = [
        ./extensions.nix
        ./settings.nix
      ];

      niksos.editor.providers.zed = {
        launchCommand = ["zeditor" "--wait"];
        desktopId = "dev.zed.Zed.desktop";
      };

      programs.zed-editor = {
        enable = true;

        installRemoteServer = true;

        extraPackages = with pkgs; [
          nil
          alejandra
        ];
      };
    };
  };
}
