{
  flake-file.inputs = {
    freesmlauncher = {
      url = "github:ndfined-crp/freesmlauncher-nix";
      inputs.nixpkgs-darwin.follows = "";
    };
  };

  den.aspects.minecraft = {
    desktop = {
      window_rules = [
        {
          matches = [
            {appId = "org.prismlauncher.PrismLauncher";}
            {appId = "org.freesmlauncher.FreesmLauncher";}
          ];
          workspace = 5;
        }
        {
          matches = [{appId = "com.mojang.*";} {appId = "Minecraft.*";}];
          workspace = 5;
          fullscreen = true;
        }
      ];
    };

    os = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        libGL
        glfw3-minecraft
      ];

      niksos.caches."freesmlauncher-nix.cachix.org" = "freesmlauncher-nix.cachix.org-1:nsRIbz74zh54nqjYmHSTrCrAYX731hKK3dmAY6plXiM=";
    };

    homeManager = {
      inputs',
      pkgs,
      ...
    }: {
      home.packages = let
        mkLauncher = launcher:
          launcher.override {
            jdks = with pkgs; [
              temurin-bin-8
              graalvmPackages.graalvm-oracle_17
              temurin-bin-21
              graalvmPackages.graalvm-oracle_25
            ];
          };
        freesmLauncher = mkLauncher inputs'.freesmlauncher.packages.default;
      in [
        (mkLauncher pkgs.prismlauncher)
        (pkgs.symlinkJoin {
          name = "freesmlauncher-${freesmLauncher.version}";
          paths = [freesmLauncher];
          nativeBuildInputs = [pkgs.makeWrapper];
          postBuild = ''
            rm "$out/bin/freesmlauncher"
            makeWrapper ${freesmLauncher}/bin/freesmlauncher "$out/bin/freesmlauncher" \
              --set QT_STYLE_OVERRIDE Fusion
          '';
          inherit (freesmLauncher) meta;
        })
      ];
    };
  };
}
