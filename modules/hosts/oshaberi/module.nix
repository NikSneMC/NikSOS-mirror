{den, ...}: {
  den = {
    hosts.x86_64-linux.oshaberi.users.niksos = {};

    aspects = {
      oshaberi = {
        includes = with den.aspects; [
          live-iso
          amnezia.scratchpad
          boot.cachyos

          niri
          noctalia
          wayland-env
          nwg-displays
          wl-clipboard
          wlr-randr
          xdg
          xkb
          dbus
          dconf
          graphics
          intel
          pipewire
          security

          theme.system
          fonts
          gtk
          qt
          pointer-cursor
          numix-icon-theme

          gdk-pixbuf
          mimeapps
          playerctl
          upower
          pavucontrol
          fcitx5
          locale

          network-manager

          nix-registry
          nix-output-monitor
          nix-prefetch-github
          terminal-core
          xdg-user-dirs
          rio.asPrimary
          helix.asPrimary
          ffmpeg
          fastfetch

          luciole.asPrimary
          luciole.archive.asPrimary
          luciole.fileChooser.asPrimary

          zen.asPrimary
          zen.audio.asPrimary
          zen.image.asPrimary
          zen.pdf.asPrimary
          zen.video.asPrimary
        ];

        os = {
          config,
          lib,
          ...
        }: let
          inherit (lib) getExe';
        in {
          boot.zfs.package = config.boot.kernelPackages.zfs_cachyos;
          fonts.fontconfig.enable = true;

          services = {
            displayManager.defaultSession = "niri";
            greetd.settings.initial_session = {
              user = "niksos";
              command = getExe' config.programs.niri.package "niri-session";
            };
          };
        };
      };

      niksos = {
        includes = with den.batteries; [host-aspects];

        homeManager = {
          assets,
          pkgs,
          ...
        }: {
          theme = {
            flavor = "mocha";
            accent = "blue";
            wallpaper = "${assets}/wallpapers/night_forest.png";
          };

          programs.noctalia.settings.lockscreen = {
            allow_empty_password = true;
            fingerprint = false;
          };

          xdg.portal = {
            extraPortals = [pkgs.xdg-desktop-portal-gtk];
            config.common.default = ["gtk"];
          };
        };
      };
    };
  };
}
