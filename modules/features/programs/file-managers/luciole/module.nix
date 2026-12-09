{
  den,
  inputs,
  ...
}: let
  metadata = {
    launchCommand = ["luciole"];
    desktopId = "dev.noctalia.luciole.desktop";
  };
in {
  flake-file.inputs = {
    luciole.url = "github:noctalia-dev/luciole";
  };

  den.aspects.luciole = den.lib.niksos.fileManager.provider "luciole" {
    includes = with den.aspects; [
      gvfs
    ];

    provides.archive = den.lib.niksos.archiveHandler.providerAt ["luciole" "archive"] "luciole" {
      includes = [den.aspects.luciole];
      homeManager.niksos.archiveHandler.providers.luciole = metadata;
    };

    provides.asPrimary = {
      homeManager = {
        inputs',
        pkgs,
        ...
      }: {
        xdg.portal = {
          enable = true;
          extraPortals = [
            inputs'.luciole.packages.default
            pkgs.xdg-desktop-portal-gtk
          ];
          config.common = {
            default = ["gtk"];
            "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
          };
        };
      };
    };

    homeManager = {
      config,
      pkgs,
      ...
    }: {
      imports = [inputs.luciole.homeModules.default];

      niksos.fileManager.providers.luciole = metadata;

      programs.luciole = {
        enable = true;
        settings = {
          browser = {
            always_show_full_path = true;
            always_show_tab_bar = false;
            chooser_show_hidden = true;
            date_format = "friendly";
            remember_folder_views = true;
            show_hidden = true;
            show_preview = false;
            show_sidebar = true;
            thumbnail_policy = "all";
            typing_mode = "typeahead";
          };
        };
      };

      xdg = {
        configFile."luciole/colors.toml".source = let
          inherit (config.theme) colors;
          tomlFormat = pkgs.formats.toml {};
          mkPalette = flavor: {
            primary = flavor.accent;
            on_primary = flavor.crust;
            primary_container = flavor.surface1;
            on_primary_container = flavor.accent;
            secondary = flavor.peach;
            on_secondary = flavor.crust;
            secondary_container = flavor.surface1;
            on_secondary_container = flavor.peach;
            tertiary = flavor.sapphire;
            on_tertiary = flavor.crust;
            tertiary_container = flavor.surface1;
            on_tertiary_container = flavor.sapphire;
            error = flavor.red;
            on_error = flavor.crust;
            error_container = flavor.surface1;
            on_error_container = flavor.red;
            surface = flavor.base;
            on_surface = flavor.text;
            on_surface_variant = flavor.subtext1;
            surface_container_low = flavor.base;
            surface_container = flavor.surface0;
            surface_container_high = flavor.surface0;
            surface_container_highest = flavor.surface1;
            outline_variant = flavor.surface1;
            shadow = flavor.crust;
            scrim = flavor.crust;
            hover = flavor.sky;
            on_hover = flavor.crust;
          };
        in
          tomlFormat.generate "luciole-colors" {
            colors = mkPalette colors;
            light = mkPalette colors.latte;
            dark = mkPalette colors.mocha;
          };
      };
    };
  };
}
