{inputs, ...}: {
  den.aspects.steam = {
    systemManager = {
      imports = with inputs.system-manager.inputs; [
        "${nixpkgs}/nixos/modules/programs/steam.nix"
        "${nixpkgs}/nixos/modules/hardware/steam-hardware.nix"
      ];
    };

    desktop = {
      window_rules = [
        {
          matches = [{appId = "steam.*";}];
          workspace = 5;
        }
        {
          matches = [{appId = "^steam$";}];
          private = true;
        }
        {
          matches = [{appId = "factorio";} {appId = "mono";} {appId = "Terraria.bin.*";} {appId = "steam_app_.*";}];
          workspace = 5;
          fullscreen = true;
        }
      ];
    };

    os = {pkgs, ...}: {
      programs.steam = {
        enable = true;
        package = pkgs.steam.override {
          extraPkgs = p:
            with p; [
              SDL2
              openal
              libglvnd
              gtk3
              mono
            ];
        };
        protontricks.enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };
    };
  };
}
