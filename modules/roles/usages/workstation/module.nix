{den, ...}: {
  den.aspects.workstation = {
    includes = with den.aspects; [
      accounts
      amnezia.scratchpad
      amberol.asPrimary
      blockbench
      # bottles
      catppuccin-tools
      celluloid.asPrimary
      dbus
      dconf
      ddcutil
      development
      discord-phoenix.asSecondary
      docker
      equibop.asPrimary
      fcitx5
      ffmpeg
      file-roller
      fonts
      gaming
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
      media
      mimeapps
      mission-center
      mpv.asSecondary
      mpv.audio.asSecondary
      numix-icon-theme
      networking
      nix-registry
      nix-ld
      noctalia.plugins
      noctalia.twoFactor
      office
      pipewire
      pointer-cursor
      playerctl
      podman-desktop
      power-profiles
      printing
      psd
      qbittorrent
      qt
      seahorse
      security
      social
      t3code
      terminal
      terminal-core
      luciole.asPrimary
      luciole.archive.asPrimary
      luciole.fileChooser.asPrimary
      upower
      wayland-session
      wezterm.asPrimary
      wireshark
      xdg
      xkb
      zathura.asPrimary
      zed
      zen.asPrimary
      udiskie

      ani-cli.noctalia-menu
      helix.discord-rpc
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
