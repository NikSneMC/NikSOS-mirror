{lib, ...}: let
  identity = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) mkDefault mkIf mkOption types;

    cfg = config.niksos.zitadel.identity;
    file = mkOption {type = types.strMatching "/.+";};
    tls = types.submodule {
      options = {
        certificateFile = file;
        privateKeyFile = file;
      };
    };
  in {
    options.niksos.zitadel.identity = mkOption {
      default = null;
      description = "Zitadel identity service backed by a dedicated local PostgreSQL database and role.";
      type = types.nullOr (types.submodule {
        options = {
          domain = mkOption {type = types.strMatching "[a-zA-Z0-9.-]+";};
          listenPort = mkOption {
            type = types.port;
            default = 8443;
          };

          masterKeyFile = file;
          tls = mkOption {
            type = types.nullOr tls;
            default = null;
            description = "Backend TLS files, or null when a trusted local reverse proxy terminates TLS.";
          };
        };
      });
    };

    config = mkIf (cfg != null) {
      services = {
        postgresql = {
          enable = true;
          ensureDatabases = ["zitadel"];
          ensureUsers = [
            {
              name = "zitadel";
              ensureDBOwnership = true;
            }
          ];
        };

        zitadel = {
          enable = true;
          package = mkDefault (pkgs.callPackage ./package.nix {});
          inherit (cfg) masterKeyFile;
          tlsMode =
            if cfg.tls == null
            then "external"
            else "enabled";
          settings = {
            Port = cfg.listenPort;
            ExternalDomain = cfg.domain;
            ExternalPort = 443;
            ExternalSecure = true;
            TLS = mkIf (cfg.tls != null) {
              CertPath = cfg.tls.certificateFile;
              KeyPath = cfg.tls.privateKeyFile;
            };

            Database.postgres.DSN = "postgresql:///zitadel?user=zitadel&host=/run/postgresql&sslmode=disable";
            DefaultInstance = {
              Features.LoginV2.Required = mkDefault false;
              LoginPolicy.AllowRegister = mkDefault false;
            };

            ServicePing.Enabled = mkDefault false;
          };
        };
      };

      systemd.services.zitadel = {
        requires = ["postgresql-setup.service"];
        after = ["postgresql-setup.service"];
      };
    };
  };
in {
  den = {
    lib.niksos = {
      zitadelBootstrap = import ./bootstrap.nix {inherit lib;};
      zitadelOrgPolicy = import ./tofunix.nix;
      zitadelUserProfile = import ./user-profile.nix;
    };

    aspects.zitadel = {
      os = {imports = [identity];};
    };
  };

  flake.nixosModules.zitadel-identity = identity;
}
