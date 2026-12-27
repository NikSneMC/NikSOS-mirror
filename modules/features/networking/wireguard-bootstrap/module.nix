{den, ...}: {
  den = {
    lib.niksos.wireguardBootstrap = import ./pair.nix {
      aspect = den.aspects.wireguard-bootstrap;
      inherit (den.lib.niksos) withSecrets;
    };

    aspects.wireguard-bootstrap = {
      os = {
        config,
        lib,
        ...
      }: let
        inherit (lib) mkOption types mkMerge mapAttrs optionalAttrs mapAttrsToList;

        text = mkOption {type = types.nonEmptyStr;};
      in {
        options.niksos.wireguard = {
          bootstrapLinks = mkOption {
            default = {};
            type = types.attrsOf (types.submodule {
              options = {
                address = text;
                peerAddress = text;
                peerPublicKey = text;
                privateKeyFile = mkOption {type = types.strMatching "/.+";};
                listenPort = mkOption {
                  type = types.nullOr types.port;
                  default = null;
                };

                listenInterface = mkOption {
                  type = types.nullOr types.nonEmptyStr;
                  default = null;
                };

                endpoint = mkOption {
                  type = types.nullOr types.nonEmptyStr;
                  default = null;
                };

                persistentKeepalive = mkOption {
                  type = types.nullOr types.ints.unsigned;
                  default = null;
                };
              };
            });
          };
        };

        config = {
          networking = {
            wireguard.interfaces =
              mapAttrs (_: link:
                {
                  inherit (link) privateKeyFile;
                  ips = [link.address];
                  peers = [
                    ({
                        publicKey = link.peerPublicKey;
                        allowedIPs = [link.peerAddress];
                      }
                      // optionalAttrs (link.endpoint != null) {inherit (link) endpoint;}
                      // optionalAttrs (link.persistentKeepalive != null) {inherit (link) persistentKeepalive;})
                  ];
                }
                // optionalAttrs (link.listenPort != null) {inherit (link) listenPort;})
              config.niksos.wireguard.bootstrapLinks;
            firewall.interfaces = mkMerge (mapAttrsToList (_: link:
                optionalAttrs (link.listenPort != null && link.listenInterface != null) {
                  ${link.listenInterface}.allowedUDPPorts = [link.listenPort];
                })
              config.niksos.wireguard.bootstrapLinks);
          };
        };
      };
    };
  };
}
