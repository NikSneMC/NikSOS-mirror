{
  config,
  lib,
  nixosModulesPath,
  pkgs,
  ...
}: let
  inherit (builtins) removeAttrs;
  inherit (lib) evalModules mkOption mkMerge mkIf;
  inherit (lib.types) attrs listOf package;
  base = evalModules {
    specialArgs = {inherit pkgs;};
    modules = [
      "${nixosModulesPath}/misc/meta.nix"
      "${nixosModulesPath}/services/desktops/gnome/gnome-keyring.nix"
      "${nixosModulesPath}/services/desktops/oo7.nix"
      {
        options = {
          environment.systemPackages = mkOption {
            type = listOf package;
            default = [];
          };
          services.dbus.packages = mkOption {
            type = listOf package;
            default = [];
          };
          xdg.portal.extraPortals = mkOption {
            type = listOf package;
            default = [];
          };
          systemd = mkOption {
            type = attrs;
            default = {};
          };
          security = mkOption {
            type = attrs;
            default = {};
          };
        };
      }
    ];
  };
  upstream =
    (base.extendModules {
      modules = [
        {
          services = {
            inherit (config.services) oo7;
            gnome = {inherit (config.services.gnome) gnome-keyring;};
          };
        }
      ];
    }).config;
in {
  options.services = {
    inherit (base.options.services) oo7;
    gnome = {inherit (base.options.services.gnome) gnome-keyring;};
  };

  config = {
    inherit (upstream) environment xdg;
    services.dbus.packages = upstream.services.dbus.packages;
    systemd.packages = upstream.systemd.packages or [];
    systemd.user.services = mkMerge [
      (upstream.systemd.user.services or {})
      (mkIf config.services.oo7.enable {
        oo7-daemon.serviceConfig = {
          ExecStart = ["" "${pkgs.oo7-server}/libexec/oo7-daemon"];
          NoNewPrivileges = true;
          PrivateUsers = false;
          PrivateNetwork = false;
          PrivateDevices = false;
          ProtectKernelModules = false;
          ProtectClock = false;
          RestrictAddressFamilies = "AF_UNIX";
          SystemCallFilter = "~@privileged @mount @reboot @swap @clock @module";
          SystemCallErrorNumber = "EPERM";
        };
      })
    ];
    security.wrappers = removeAttrs (upstream.security.wrappers or {}) ["oo7-daemon"];
    assertions = [
      {
        assertion = !(config.services.oo7.enable && config.services.gnome.gnome-keyring.enable);
        message = "Choose only one Secret Service provider for managed users.";
      }
    ];
  };
}
