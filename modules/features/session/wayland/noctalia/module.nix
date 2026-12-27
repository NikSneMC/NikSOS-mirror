{
  den,
  inputs,
  ...
}: let
  inherit (den.lib.niksos) argv;
in {
  flake-file.inputs = {
    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    noctalia-plugins-official = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };

    noctalia-plugins-community = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };

    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
  };

  den.aspects.noctalia = {
    desktop = {
      layer_rules = [
        {
          namespaces = ["^noctalia-backdrop"];
          backdrop = true;
        }
        {
          namespaces = ["noctalia-notification" "noctalia-panel"];
          private = true;
        }
      ];

      binds = import ./binds.nix {inherit argv;};
    };

    provides = {
      plugins = {
        includes = with den.aspects; [
          noctalia
          noctalia-plugins
        ];
      };
      twoFactor = {
        includes = with den.aspects; [noctalia];

        homeManager = {
          imports = [./launcher/2fa.nix];
        };

        desktop = {
          binds = {
            "Mod+Shift+A" = {
              description = "Open 2fa menu";
              command = argv "noctalia" "msg" "panel-toggle" "launcher" "/2fa ";
            };
          };
        };
      };
    };

    os = {
      config,
      inputs',
      ...
    }: {
      imports = [inputs.noctalia-greeter.nixosModules.default];

      niksos.caches."noctalia.cachix.org" = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";

      services.displayManager.noctalia-greeter = {
        enable = true;
        package = inputs'.noctalia-greeter.packages.default;

        settings = {
          cursor.theme = let
            inherit (config.theme) flavor accent;
          in "catppuccin-${flavor}-${accent}-cursors";
          appearance = {
            password_style = "random";
            hide_logo = true;
          };
        };
      };
    };

    homeManager = {
      imports = [
        ./home.nix
      ];
    };
  };
}
