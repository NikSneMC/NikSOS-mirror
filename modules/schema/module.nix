{lib, ...}: let
  inherit (lib) mkOption types;
in {
  den.schema = {
    host = {
      options = {
        role = mkOption {
          type = types.enum [
            "workstation"
            "server"
            "gateway"
            "live-iso"
          ];
          default = "workstation";
        };

        hostKey = mkOption {
          type = types.nullOr types.str;
          default = null;
        };

        inventoryScope = mkOption {
          type = types.nullOr types.str;
          default = null;
        };

        visibleInventoryScopes = mkOption {
          type = types.listOf (types.nullOr types.str);
          default = [];
        };

        builder = {
          clients = mkOption {
            type = types.listOf types.nonEmptyStr;
            default = [];
            description = "Sibling hosts explicitly trusted to use the Nix daemon.";
          };
          enable = mkOption {
            type = types.bool;
            default = false;
          };

          maxJobs = mkOption {
            type = types.int;
            default = 1;
          };

          speedFactor = mkOption {
            type = types.int;
            default = 1;
          };

          systems = mkOption {
            type = types.listOf types.str;
            default = [];
          };

          supportedFeatures = mkOption {
            type = types.listOf types.str;
            default = [];
          };
        };
      };
    };

    user = {
      options = {
        email = mkOption {
          type = types.nullOr types.str;
          default = null;
        };

        sshKeys = mkOption {
          type = types.listOf types.str;
          default = [];
          example = ["ssh-ed25519 AAAAC3Nza... niksne@konran"];
        };
      };
    };
  };
}
