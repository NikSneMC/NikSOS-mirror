{
  config,
  lib,
  ...
}: let
  inherit (import ./lib.nix {inherit lib;}) mkBinds;
  inherit (config.lib.niri.actions) spawn;
  inherit (config.niksos) browser discordClient;
  noctalia-launcher = spawn "noctalia" "msg" "panel-toggle" "launcher";
  toggle_scratchpad = selector: command: spawn "fish" "-c" "niri msg action close-window --id $(niri msg -j windows | jaq -c '.[] | select(${selector}) | .id') || ${command}";
in {
  programs.niri.settings.binds = mkBinds true {
    "Mod+D" = {
      desc = "Launch primary Discord client";
      action = spawn discordClient.primary.launchCommand;
    };
    "Mod+Shift+A" = {
      desc = "Open 2fa menu";
      action = noctalia-launcher "/2fa ";
    };
    "Mod+Shift+B" = {
      desc = "Launch secondary browser";
      action = spawn browser.secondary.launchCommand;
    };
    "Mod+Shift+C" = {
      desc = "Launch color picker";
      action = spawn "hyprpicker" "--autocopy" "--notify" "--lowercase-hex";
    };
    "Mod+Shift+D" = {
      desc = "Launch secondary Discord client";
      action = spawn discordClient.secondary.launchCommand;
    };
    "Mod+Shift+M" = {
      desc = "Launch mail client";
      action = spawn "thunderbird";
    };
    "Mod+Shift+P" = {
      desc = "Launch music player";
      action = spawn "spotify";
    };
    "Mod+Shift+T" = {
      desc = "Launch Telegram";
      action = spawn "AyuGram";
    };
    "Mod+Shift+V" = {
      desc = "Launch vibecode app";
      action = spawn "t3code";
    };
    "Mod+Shift+W" = {
      desc = "Launch ani-cli";
      action = spawn "ani-cli";
    };
    "Mod+Ctrl+A" = {
      desc = "Toggle anti RKN software";
      action = toggle_scratchpad ".title == \"AmneziaVPN\"" "AmneziaVPN";
    };
  };
}
