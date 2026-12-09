{den, ...}: {
  den.aspects.workstation = {
    includes = with den.aspects; [
      accounts
      backlight
      blockbench
      boot
      # bottles
      browsers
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
      gaming
      gdk-pixbuf
      gcr
      gnome-keyring
      gnome-settings-daemon
      graphics
      gtk
      gvfs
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
      # rio
      seahorse
      security
      social
      t3code
      terminal
      luciole
      upower
      wayland-session
      wezterm
      wireshark
      xdg
      xkb
      zed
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
