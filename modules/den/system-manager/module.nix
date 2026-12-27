{
  assets,
  config,
  den,
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkDefault mkOption mkOverride mapAttrs' nameValuePair mkIf;
  inherit (lib.types) str;

  homeEnv = den.lib.home-env.makeHomeEnv {
    className = "homeManager";
    ctxName = "hm-system-manager";
    optionPath = "home-manager";
    supportedOses = ["systemManager"];
    getModule = _: den.lib.niksos.systemManagerHomeModule;
    forwardPathFn = {user, ...}: ["home-manager" "users" user.userName];
    schemaIncludes = config.den.schema.hm-host.includes or [];
  };
in {
  flake-file.inputs.system-manager = {
    url = "github:numtide/system-manager";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-compat.follows = "flake-compat";
      userborn.inputs = {
        flake-parts.follows = "flake-parts";
        pre-commit-hooks-nix.follows = "git-hooks";
        systems.follows = "systems";
      };
    };
  };

  den = {
    lib.niksos.systemManagerHomeModule = {
      imports = [inputs.home-manager.nixosModules.home-manager ./home-activation.nix];
    };

    classes = {
      systemManager = {
        description = "System Manager configuration for a non-NixOS host";
      };
    };

    policies.os-to-system-manager = {host, ...}:
      lib.optional ((host.class or "") == "systemManager") (
        den.lib.policy.route {
          fromClass = "os";
          intoClass = "systemManager";
          path = [];
        }
      );

    default.includes = with den.policies; [os-to-system-manager];

    schema = {
      host.includes = [homeEnv.battery];
      user.includes = [homeEnv.userDetect];
    };

    aspects.system-manager-base = {host, ...}: {
      includes = with den.aspects; [nix];

      systemManager = {
        imports = [
          "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/config/fonts/packages.nix"
          "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/config/xdg/icons.nix"
          "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/config/xdg/menus.nix"
          "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/config/xdg/mime.nix"
          "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/dconf.nix"
          "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/services/desktops/accountsservice.nix"
          "${inputs.system-manager.inputs.nixpkgs}/nixos/modules/services/misc/nix-gc.nix"
          ./stubs/console.nix
          ./stubs/audio.nix
          ./stubs/power.nix
          ./stubs/uinput.nix
          (import ./stubs/boot.nix inputs.system-manager)
          ./autostart.nix
          ./dconf.nix
          ./dbus.nix
          ./fuse.nix
          ./keyring.nix
          ./portal.nix
          ./desktop-data.nix
          ./display-manager.nix
          ./greetd.nix
          ./nix-daemon.nix
          ./nss.nix
          (import ./user-units.nix inputs.system-manager)
          ./polkit.nix
          ./profile-environment.nix
          ./resolved.nix
          ./proxy.nix
          ./service-accounts.nix
          ./shell-environment.nix
          ./udev.nix
          ./version.nix
          ./xkb.nix
        ];
        options.networking.hostName = mkOption {
          type = str;
          description = "Den host name. The host OS owns the running hostname.";
        };
        config = {
          nixpkgs.hostPlatform = host.system;
          nix.enable = mkDefault false;
          system-manager.linkCurrentSystem = mkDefault false;
          services.userborn.enable = mkOverride 900 false;
          nixpkgs.config.allowUnfree = mkDefault true;
          users.users =
            host.users
            |> mapAttrs' (_: user:
              nameValuePair user.userName {
                enable = mkDefault false;
                isNormalUser = mkDefault true;
                home = mkDefault "/home/${user.userName}";
              });
          home-manager = mkIf (host.users != {}) {
            useGlobalPkgs = true;
            sharedModules = [./home-compat.nix];
            enableLegacyProfileManagement = true;
            extraSpecialArgs = {inherit assets inputs;};
          };
        };
      };
    };
  };
}
