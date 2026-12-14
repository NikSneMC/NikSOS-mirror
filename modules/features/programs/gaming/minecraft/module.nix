{
  den.aspects.minecraft = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "org.prismlauncher.PrismLauncher";}];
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
    };

    homeManager = {pkgs, ...}: {
      home.packages = with pkgs; [
        (prismlauncher.override {
          jdks = [
            temurin-bin-8
            graalvmPackages.graalvm-oracle_17
            temurin-bin-21
            graalvmPackages.graalvm-oracle_25
          ];
        })
      ];
    };
  };
}
