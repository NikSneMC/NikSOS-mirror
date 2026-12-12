{den, ...}: {
  den.aspects.workstation = {
    includes = with den.aspects; [
      accounts
      amnezia.scratchpad
      amberol.asPrimary
      backlight
      blockbench
      boot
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
      gnome-keyring
      gnome-settings-daemon
      graphics
      gtk
      gtk-file-chooser.asSecondary
      gvfs
      helium.asSecondary
      helix.asPrimary
      java
      jetbrains
      kanata
      kdeconnect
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
      openssh-hardened
      pipewire
      plymouth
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
      imports = [./niri-rules.nix];
      xdg.portal.config.common.default = ["gtk"];
    };

    os = {
      hardware.enableRedistributableFirmware = true;
    };
  };
}
