{
  config,
  lib,
  pkgs,
  utils,
  ...
}: let
  inherit (lib) mapAttrs' mkForce nameValuePair;
  cfg = config.home-manager;
  driverVersion =
    if cfg.enableLegacyProfileManagement
    then "0"
    else "1";
  activate = pkgs.writeShellScript "system-manager-home-activate" ''
    set -eu
    runtime="''${XDG_RUNTIME_DIR:-/run/user/$UID}"
    if [ -S "$runtime/bus" ]; then
      export XDG_RUNTIME_DIR="$runtime"
      export DBUS_SESSION_BUS_ADDRESS="unix:path=$runtime/bus"
      exec "$1/activate" --driver-version ${driverVersion}
    fi
    exec ${pkgs.dbus}/bin/dbus-run-session \
      --dbus-daemon=${pkgs.dbus}/bin/dbus-daemon \
      --config-file=${pkgs.dbus}/share/dbus-1/session.conf \
      -- "$1/activate" --driver-version ${driverVersion}
  '';
in {
  systemd.services =
    mapAttrs' (_: {home, ...}:
      nameValuePair "home-manager-${utils.escapeSystemdPath home.username}" {
        serviceConfig.ExecStart = mkForce "${pkgs.bash}/bin/bash -l ${activate} ${home.activationPackage}";
      })
    cfg.users;
}
