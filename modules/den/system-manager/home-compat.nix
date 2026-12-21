{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (builtins) toString;
  inherit (lib) optionals unique escapeShellArgs subtractLists mkOption mkMerge mkIf elem getLib;
  inherit (lib.types) enum listOf package;
  broker = config.niksos.sessionBusImplementation == "broker";
  busConfig = "${pkgs.dbus}/share/dbus-1/session.conf";
  portalPackages = [pkgs.xdg-desktop-portal] ++ config.xdg.portal.extraPortals;
  busPackages = config.niksos.sessionBusPackages ++ optionals config.xdg.portal.enable portalPackages;
  busServices = pkgs.buildEnv {
    name = "session-bus-services";
    paths = unique busPackages;
    pathsToLink = ["/share/dbus-1/services"];
    postBuild = ''
      for path in ${escapeShellArgs (map toString (subtractLists config.niksos.sessionBusPackages busPackages))}; do
        for dir in share/dbus-1/system-services share/dbus-1/system.d etc/dbus-1/system.d; do
          if [ -d "$path/$dir" ]; then
            printf '%s requires system D-Bus registration (%s)\n' "$path" "$dir" >&2
            exit 1
          fi
        done
      done
      mkdir -p "$out/share/dbus-1/services"
    '';
  };
in {
  options.niksos = {
    sessionBusImplementation = mkOption {
      type = enum ["dbus" "broker"];
      default = "dbus";
      internal = true;
    };
    sessionBusPackages = mkOption {
      type = listOf package;
      default = [];
    };
  };

  config = mkMerge [
    {
      xdg.configFile."systemd/user/dbus.service.d/10-niksos.conf".text =
        if broker
        then ''
          [Service]
          Type=notify-reload
          ExecStart=
          ExecStart=${pkgs.dbus-broker}/bin/dbus-broker-launch --scope user --config-file=${busConfig}
          ExecReload=
        ''
        else ''
          [Service]
          Type=notify
          ExecStart=
          ExecStart=${pkgs.dbus}/bin/dbus-daemon --config-file=${busConfig} --address=systemd: --nofork --nopidfile --systemd-activation --syslog-only
          ExecReload=
          ExecReload=${pkgs.dbus}/bin/dbus-send --print-reply --session --type=method_call --dest=org.freedesktop.DBus / org.freedesktop.DBus.ReloadConfig
        '';
    }
    (mkIf (busPackages != []) {
      systemd.user.packages = unique busPackages;
      xdg.dataFile."dbus-1/services" = {
        source = "${busServices}/share/dbus-1/services";
        recursive = true;
      };
    })
    (mkIf (config.dconf.settings != {} && !(elem pkgs.dconf busPackages)) {
      xdg.dataFile."dbus-1/services/ca.desrt.dconf.service".text = ''
        [D-BUS Service]
        Name=ca.desrt.dconf
        Exec=${getLib pkgs.dconf}/libexec/dconf-service
      '';
    })
  ];
}
