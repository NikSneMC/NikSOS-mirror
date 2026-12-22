{den, ...}: {
  den.aspects.workstation = {
    includes = with den.aspects; [
      accounts
      # bottles
      catppuccin-tools
      dbus
      dconf
      ddcutil
      development
      docker
      fcitx5
      ffmpeg
      file-roller
      fonts
      gdk-pixbuf
      gcr
      gnome-settings-daemon
      graphics
      gtk
      gtk-file-chooser.asSecondary
      gvfs
      helium.asSecondary
      helix.asPrimary
      java
      jetbrains
      kdeconnect
      keyring
      kubernetes
      locale
      location
      loupe.asPrimary
      mimeapps
      mission-center
      numix-icon-theme
      networking
      nix-registry
      nix-ld
      noctalia
      office
      pipewire
      pointer-cursor
      playerctl
      podman-desktop
      power-profiles
      printing
      psd
      qt
      seahorse
      security
      t3code
      terminal
      terminal-core
      luciole.asPrimary
      luciole.archive.asPrimary
      luciole.fileChooser.asPrimary
      upower
      wayland-session
      rio.asPrimary
      wireshark
      xdg
      xkb
      zathura.asPrimary
      zed
      zen.asPrimary
      udiskie

      helix.languages
      theme.system
    ];

    homeManager = {
      xdg.portal.config.common.default = ["gtk"];
    };

    nixos = {
      hardware.enableRedistributableFirmware = true;
    };
  };
}
