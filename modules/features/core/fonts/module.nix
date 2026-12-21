let
  defaultFonts = {
    serif = ["Noto Serif"];
    sansSerif = ["Noto Sans"];
    monospace = ["JetBrainsMono Nerd Font Mono"];
    emoji = [];
  };
in {
  den.aspects.fonts = {
    os = {pkgs, ...}: {
      fonts = {
        enableDefaultPackages = false;
        packages = with pkgs; [
          corefonts
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-color-emoji
          nerd-fonts.jetbrains-mono
          nerd-fonts.noto
        ];
      };
    };

    nixos = {
      fonts.fontconfig = {inherit defaultFonts;};
    };

    systemManager = {
      home-manager.sharedModules = [
        {fonts.fontconfig = {inherit defaultFonts;};}
      ];
    };
  };
}
