{
  inputs,
  lib,
  pkgs,
  ...
}: let
  inherit (builtins) mapAttrs attrValues;
  inherit (lib) filterAttrs hasPrefix removePrefix mapAttrsToList;
in {
  home.packages = with pkgs; [
    fzf
    grim
    qrencode
    slurp
    speedtest-cli
    tesseract
  ];

  programs.noctalia.settings = {
    plugins = {
      auto_update = "none";
      enabled = [
        "aristides/udiskie"
        "cleboost/anilist"
        "fel/ocr"
        "fisherman/mathsym"
        "icefish/phone-connect"
        "kjvdven/case-convert"
        "mhdomer/kumacat"
        "nightwatch75/file-search"
        "nightwatch75/todo"
        "nilsonlinux/speedtest-meter"
        "noctalia/bongocat"
        "noctalia/kaomoji"
        "noctalia/notes"
        "noctalia/translator"
        "notfinaldev/web-search"
        "thepunkoff/pomodoro"
        "whyoolw/sharednd"
        "yocraft/qrcode"
        "zyrex/run-path"
      ];

      source = let
        prefix = "noctalia-plugins-";
      in
        inputs
        |> filterAttrs (name: _: hasPrefix prefix name)
        |> mapAttrs (_: toString)
        |> mapAttrs (_: removePrefix prefix)
        |> mapAttrs (name: location: {
          enabled = true;
          inherit name location;
          kind = "path";
        })
        |> attrValues;
    };

    plugin_settings = {
      "aristides/udiskie" = {
        manager_open_near_click = true;
        manager_placement = "attached";
      };
      "mhdomer/kumacat" = {
        cat_color = "on_surface_variant";
        cat_color_mode = "custom";
        show_metric_percent = true;
      };
      "nightwatch75/file-search" = {
        exclude_dirs = "node_modules, target";
        panel_open_near_click = false;
        panel_placement = "floating";
        panel_position = "center";
      };
      "nilsonlinux/speedtest-meter" = {
        speedtest_position = "center";
      };
      "noctalia/notes" = {
        panel_position = "center";
      };
      "notfinaldev/web-search" = {
        provider = "duckduckgo";
        links =
          {
            GitHub = "https://github.com";
            Codeberg = "https://codeberg.org";
            YouTube = "https://youtube.com";
            Gmail = "https://mail.google.com";
            Reddit = "https://reddit.com";
          }
          |> mapAttrsToList (name: url: "${name}|${url}");
      };
      "thepunkoff/pomodoro" = {
        panel_placement = "floating";
        panel_position = "center";
      };
    };
  };
}
