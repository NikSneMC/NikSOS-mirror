{
  assets,
  den,
  config,
  lib,
  ...
}: let
  inherit (config.niksos.kaseijin) example;
  inherit (lib) mkEnableOption optionalAttrs;
in {
  options.niksos.kaseijin.example = mkEnableOption "the public Kaseijin example deployment" // {default = true;};

  config = {
    den.hosts.x86_64-linux = optionalAttrs example {
      kaseijin.users.ubuntu.aspect = den.aspects.kaseijin-desktop;
    };

    den.aspects.kaseijin-desktop = {
      includes = [den.batteries.host-aspects];

      homeManager = {
        theme = {
          flavor = "mocha";
          accent = "blue";
          wallpaper = "${assets}/wallpapers/night_forest.png";
        };
      };
    };

    den.aspects.kaseijin = {
      includes = with den.aspects; [
        system-manager-base
        workstation
        niri
      ];

      systemManager = {
        inputs',
        lib,
        ...
      }: let
        inherit (lib) mkForce;
      in {
        system.stateVersion = "24.05";
        nix = {
          enable = true;
          settings = {
            allowed-users = mkForce ["*"];
            trusted-users = mkForce ["root"];
            build-users-group = "nixbld";
            auto-allocate-uids = false;
            use-cgroups = mkForce false;
          };
        };
        programs.nh.clean.enable = mkForce false;
        boot = {
          kernelPackages.kernel.features.ia32Emulation = true;
          binfmt.emulatedSystems = [];
        };
        virtualisation.docker.storageDriver = "overlay2";
        services.displayManager.noctalia-greeter.enable = true;
        services.greetd.settings = optionalAttrs example {
          initial_session = {
            user = "ubuntu";
            command = "${inputs'.niri.packages.niri-unstable}/bin/niri-session";
            service = "niksos-greetd";
          };
        };
      };
    };
  };
}
