{
  assets,
  den,
  inputs,
  lib,
  ...
}: let
  inherit (builtins) attrValues any elem;
  inherit (lib) mkDefault optionalAttrs mapAttrsToList unique;
in {
  den = {
    migrations.user-host-content.acknowledged = true;

    schema = {
      host.includes = [(den.batteries.user-aspects {users = ["niksne"];})];

      user.classes = mkDefault ["homeManager"];
    };

    default = {
      includes = with den.batteries; [
        define-user
        inputs'
        self'

        hostname

        den.aspects.base

        ({user, ...}: {
          os = {
            users.users.${user.userName}.openssh.authorizedKeys.keys =
              user.sshKeys |> unique;
          };
        })

        ({host, ...}:
          optionalAttrs (host.users
            |> attrValues
            |> any (u: elem "homeManager" u.classes)) {
            os = {
              home-manager = {
                extraSpecialArgs = {inherit assets inputs;};

                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
              };
            };
          })

        ({host, ...}: {
          os = {
            nixpkgs.overlays =
              {inherit (inputs) master unstable stable;}
              |> mapAttrsToList (
                name: input: _: _: {
                  ${name} = import input {
                    inherit (host) system;

                    config.allowUnfree = true;
                  };
                }
              );
          };
        })
      ];

      homeManager = {osConfig, ...}: {
        home = {
          inherit (osConfig.system) stateVersion;
        };

        manual = {
          html.enable = false;
          json.enable = false;
          manpages.enable = false;
        };

        programs.home-manager.enable = true;
      };
    };
  };
}
