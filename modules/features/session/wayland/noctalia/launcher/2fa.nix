{
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (lib) escapeShellArg getExe getExe';
in {
  programs.noctalia.settings.shell.launcher.dmenu.entry."2fa" = let
    jsonFile = "${config.home.homeDirectory}/.2fa.json";

    jaq = getExe pkgs.jaq;
    notify = getExe' pkgs.libnotify "notify-send";
    wlCopy = getExe' pkgs.wl-clipboard "wl-copy";

    script = pkgs.writeShellScript "noctalia-2fa-copy" ''
      set -euo pipefail

      fail() {
        ${notify} '2FA code not copied' "$1"
        exit 1
      }

      if [[ $# != 1 ]]; then
        fail 'No account selected.'
      fi

      if ! secret=$(${jaq} -er --arg account "$1" '
        [ .db.entries[]
          | select(("\(.name)\t\(.issuer)" | ascii_downcase) == $account)
        ]
        | select(length == 1)
        | .[0].info.secret
        | select(type == "string" and length > 0)
      ' ${escapeShellArg jsonFile} 2>/dev/null); then
        fail 'Could not find a unique key for the selected account.'
      fi

      if ! token=$(printf '%s\n' "$secret" | ${getExe pkgs.oath-toolkit} --totp --base32 --digits=6 - 2>/dev/null) || [[ ! $token =~ ^[0-9]{6}$ ]]; then
        fail 'Could not generate a six-digit code.'
      fi

      if ! printf '%s' "$token" | ${wlCopy} --type text/plain; then
        fail 'Could not write to the clipboard.'
      fi

      ${notify} "Copied token for $1"
    '';
  in {
    prefix = "2fa";
    label = "2FA Codes";
    glyph = "auth-2fa";
    freeform = false;
    global = false;

    command = ''
      ${jaq} -r \
        '.db.entries[]
        | "\(.name)\t\(.issuer)"
        | ascii_downcase' \
        ${escapeShellArg jsonFile}
    '';

    exec = "${script} {selection}";
  };
}
