{
  den,
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkDefault mkOption;
  inherit (lib.types) nonEmptyStr nullOr;
  inherit (den.lib.niksos) mkProgramCapability;
in {
  flake-file.inputs = {
    nixcord = {
      url = "github:4evy/nixcord";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-ci.follows = "";
        nixpkgs-packages.follows = "nixpkgs";
        home-manager.follows = "home-manager";
        nix-darwin.follows = "";
      };
    };
  };

  den = {
    lib.niksos.discordClient = mkProgramCapability {
      name = "discordClient";
      baseAspect = "discord-client";
      roles = ["primary" "secondary"];
      metadata = {
        appId = mkOption {
          type = nonEmptyStr;
          description = "Wayland application ID of the client's windows.";
        };
        desktopId = mkOption {
          type = nullOr nonEmptyStr;
          default = null;
          description = "Desktop entry ID that advertises the discord URL scheme.";
        };
      };
    };

    aspects.discord-client = {
      desktop = {
        window_rules = [
          {
            capability.name = "discordClient";
            workspace = 4;
            private = true;
          }
        ];

        binds = {
          "Mod+D" = {
            description = "Launch primary Discord client";
            command.capability = "discordClient";
          };
          "Mod+Shift+D" = {
            description = "Launch secondary Discord client";
            command.capability = "discordClient";
            command.role = "secondary";
            optional = true;
          };
        };
      };

      xdgApps = {
        capabilities.discordClient = ["x-scheme-handler/discord"];
      };

      homeManager = {config, ...}: let
        inherit (config.theme) flavor accent;
        themes = [
          "https://catppuccin.github.io/discord/dist/catppuccin-${flavor}-${accent}.theme.css"
          "https://raw.githubusercontent.com/NikSneMC/discord-css/main/jetbrainsmono-nerd-font.css"
          "https://raw.githubusercontent.com/NikSneMC/discord-css/main/make-discord-ui-great-again.css"
        ];
      in {
        imports = [inputs.nixcord.homeModules.nixcord];
        options = den.lib.niksos.discordClient.options config;

        config = {
          programs.nixcord = {
            enable = true;
            discord.enable = mkDefault false;
            config = {
              autoUpdate = true;
              autoUpdateNotification = true;
              disableMinSize = true;
              themeLinks = themes;
              enabledThemeLinks = themes;
              enableReactDevtools = true;
              frameless = true;
              notifyAboutUpdates = true;
            };
          };
        };
      };
    };
  };
}
