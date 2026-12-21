{
  config,
  lib,
  ...
}: let
  inherit (builtins) toString;
  inherit (lib) unique escapeXML mkOption mkMerge mkIf concatMapStrings;
  inherit (lib.types) bool enum listOf package;

  packages = unique config.services.dbus.packages;
  systemIncludes = pkg: let
    path = escapeXML (toString pkg);
  in ''
    <servicedir>${path}/share/dbus-1/system-services</servicedir>
    <includedir>${path}/share/dbus-1/system.d</includedir>
    <includedir>${path}/etc/dbus-1/system.d</includedir>
  '';
in {
  options.services.dbus.enable = mkOption {
    type = bool;
    default = true;
    description = "Whether to register managed packages with the parent OS's D-Bus.";
  };

  options.services.dbus.implementation = mkOption {
    type = enum ["dbus" "broker"];
    default = "dbus";
    description = "Implementation of D-Bus for managed accounts; the system bus remains owned by the parent OS.";
  };

  options.services.dbus.packages = mkOption {
    type = listOf package;
    default = [];
    description = ''
      Packages whose activation files and bus policy are registered with the
      existing system D-Bus and whose session services are made available to
      System Manager-managed users.
    '';
  };

  config = mkMerge [
    {
      home-manager.sharedModules = [
        {
          niksos.sessionBusImplementation = config.services.dbus.implementation;
          niksos.sessionBusPackages =
            if config.services.dbus.enable
            then packages
            else [];
        }
      ];
    }
    (mkIf (config.services.dbus.enable && packages != []) {
      environment.etc."dbus-1/system.d/90-niksos-packages.conf".text = ''
        <!DOCTYPE busconfig PUBLIC "-//freedesktop//DTD D-Bus Bus Configuration 1.0//EN"
          "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
        <busconfig>
        ${concatMapStrings systemIncludes packages}
        </busconfig>
      '';
    })
  ];
}
