{den, ...}: {
  den.aspects.workstation = {
    includes = with den.aspects; [
      accounts
      backlight
      blockbench
      boot
      # bottles
      catppuccin-tools
      dbus
      dconf
      ddcutil
      development
      discord.asSecondary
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
      media
      mimeapps
      mission-center
      numix-icon-theme
      networking
      nix-registry
      nix-ld
      noctalia
      office
      openssh-hardened
      pipewire
      plymouth
      pointer-cursor
      playerctl
      podman
      podman-compose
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

    os = {
      hardware.enableRedistributableFirmware = true;
    };
  };
}
