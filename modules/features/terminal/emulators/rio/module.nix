{
  den,
  inputs,
  ...
}: {
  flake-file.inputs = {
    rio = {
      # url = "github:raphamorim/rio"; # FIXME: https://github.com/raphamorim/rio/pull/2091
      url = "github:orafaelfragoso/rio/nix-oniguruma";
      inputs = {
        flake-parts.follows = "flake-parts";
        rust-overlay = {
          follows = "rust-overlay";
          inputs.nixpkgs.follows = "rio/nixpkgs";
        };
        systems.follows = "systems";
      };
    };
  };

  den.aspects = {
    rio-terminfo = {
      os = {pkgs, ...}: {
        environment.systemPackages = [
          (pkgs.callPackage (import ./terminfo.nix {inherit inputs;}) {})
        ];
      };
    };

    rio = den.lib.niksos.terminalEmulator.provider "rio" {
      includes = [den.aspects.editor];

      homeManager = {
        config,
        inputs',
        lib,
        ...
      }: let
        inherit (builtins) tail;
        inherit (lib) getExe' head mkForce;
        inherit (config.niksos.editor) primary;
      in {
        niksos.terminalEmulator.providers.rio = {
          launchCommand = [(getExe' config.programs.rio.package "rio")];
          desktopId = "rio.desktop";
          appId = "Rio";
        };

        programs.rio = {
          enable = true;

          package = inputs'.rio.packages.default.overrideAttrs {
            doCheck = false;
          };

          settings = {
            colors = with config.theme.colors; {
              tabs = mkForce "#${text}";
              tabs-active = mkForce "#${accent}";
              tabs-active-highlight = mkForce "#${accent}";
            };
            confirm-before-quit = false;
            fonts = {
              family = "JetBrainsMono Nerd Font Mono";
              size = 15;
              extras = [{family = "Noto Sans Mono CJK JP";}];
              emoji = [{family = "Noto Color Emoji";}];
              symbol-map = [
                {
                  start = "4E00";
                  end = "9FFF";
                  font-family = "Noto Sans Mono CJK JP";
                }
              ];
            };
            copy-on-select = true;
            editor = {
              program = head primary.launchCommand;
              args = tail primary.launchCommand;
            };
            navigation = {
              mode = "Tab";
              use-split = false;
              hide-if-single = false;
            };
            padding = [0];
            panel.padding = [0];
            renderer.performance = "high";
            scroll = {
              multiplier = 10.0;
              divider = 0.5;
            };
            window = {
              opacity = 0.85;
              blur = true;
              decorations = "Transparent";
            };
            bindings.keys = [
              {
                key = "h";
                "with" = "control";
                action = "SelectPrevTab";
              }
              {
                key = "l";
                "with" = "control";
                action = "SelectNextTab";
              }
              {
                key = "h";
                "with" = "control | shift";
                action = "MoveCurrentTabToPrev";
              }
              {
                key = "l";
                "with" = "control | shift";
                action = "MoveCurrentTabToNext";
              }
            ];
          };
        };
      };
    };
  };
}
