{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.dconf;
  profiles = "${config.environment.etc.dconf.source}/profile";
in {
  config = lib.mkIf (cfg.packages != []) {
    environment.etc.dconf.enable = false;

    environment.systemPackages = [
      (pkgs.writeShellScriptBin "niksos-dconf-profile" ''
        if [ "$#" -lt 2 ]; then
          printf 'Usage: niksos-dconf-profile PROFILE COMMAND [ARG...]\n' >&2
          exit 2
        fi
        case "$1" in
          */*|.|..) printf 'Expected a dconf profile name, not a path\n' >&2; exit 2 ;;
        esac
        export DCONF_PROFILE=${lib.escapeShellArg profiles}/"$1"
        if [ ! -f "$DCONF_PROFILE" ]; then
          printf 'No such managed dconf profile: %s\n' "$1" >&2
          exit 2
        fi
        shift
        exec "$@"
      '')
    ];
  };
}
