{
  den,
  inputs,
  ...
}: let
  inherit (den.lib.niksos) argv;
in {
  flake-file.inputs = {
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
  };

  den.aspects.spicetify = {
    desktop = {
      window_rules = [
        {
          matches = [{appId = "spotify";}];
          workspace = 2;
          private = true;
        }
      ];

      binds = {
        "Mod+Shift+P" = {
          description = "Launch music player";
          command = argv "spotify";
        };
      };
    };

    homeManager = {
      inputs',
      config,
      ...
    }: {
      imports = [
        inputs.spicetify-nix.homeManagerModules.default
      ];

      programs.spicetify = let
        spicePkgs = inputs'.spicetify-nix.legacyPackages;
      in {
        enable = true;

        windowManagerPatch = true;
        wayland = true;
        experimentalFeatures = true;

        theme = spicePkgs.themes.catppuccin;

        colorScheme = config.theme.flavor;

        enabledExtensions = with spicePkgs.extensions; [
          autoSkipVideo
          bookmark
          keyboardShortcut
          loopyLoop
          shuffle
          trashbin
          powerBar
          seekSong
          fullAlbumDate
          goToSong
          wikify
          songStats
          showQueueDuration
          copyToClipboard
          hidePodcasts
          adblock
          autoSkip
          playNext
          volumePercentage
          copyLyrics
          playingSource
          queueTime
          coverAmbience
          extendedCopy
        ];

        enabledCustomApps = with spicePkgs.apps; [
          lyricsPlus
        ];
      };
    };
  };
}
