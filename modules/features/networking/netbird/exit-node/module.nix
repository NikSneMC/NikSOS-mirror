{den, ...}: {
  den.aspects.netbird-exit-node = {
    os = {
      config,
      lib,
      ...
    }: let
      inherit (builtins) listToAttrs;
      inherit (lib) mkOption types mkIf mapAttrs mapAttrsToList mkMerge genAttrs optionalAttrs unique;
      nodes = config.niksos.netbird.exitNodes;
      clients = builtins.attrValues config.services.netbird.clients;
      distinct = project: let
        values = map project clients;
      in
        builtins.length values == builtins.length (unique values);
      resources = {
        interfaces = client: client.interface;
        ports = client: client.port;
        services = client: client.service.name;
        "state directories" = client: client.dir.state;
        "runtime directories" = client: client.dir.runtime;
      };
      environment = node:
        {
          NB_MANAGEMENT_URL = node.managementUrl;
          NB_DISABLE_DNS = "true";
          NB_DISABLE_CLIENT_ROUTES = "true";
        }
        // optionalAttrs (node.peerName != null) {NB_HOSTNAME = node.peerName;};
    in {
      options.niksos.netbird.exitNodes = mkOption {
        default = {};
        description = "Internet exit or LAN forwarding peers keyed by NixOS NetBird client instance name.";
        type = types.attrsOf (types.submodule ({name, ...}: {
          options = {
            managementUrl = mkOption {
              type = types.strMatching "https://[^[:space:]]+";
              description = "HTTPS URL of the NetBird control plane.";
            };
            peerName = mkOption {
              type = types.nullOr types.nonEmptyStr;
              default = null;
              description = "Name advertised to NetBird management; null uses the local hostname.";
            };
            interface = mkOption {
              type = types.nonEmptyStr;
              default =
                if name == "netbird"
                then "netbird0"
                else "nb-${name}";
            };
            port = mkOption {
              type = types.port;
              default = 51821;
            };
            enableRouting = mkOption {
              type = types.bool;
              default = false;
              description = "Enable NetBird's routing-server settings for this deployment. Does not advertise routes or include the forwarding aspect.";
            };
            listenInterfaces = mkOption {
              type = types.listOf (types.strMatching "[a-zA-Z0-9_.-]{1,15}");
              default = [];
              description = "Uplink interfaces allowed to receive direct NetBird peer traffic.";
            };
            setupKeyFile = mkOption {
              type = types.nullOr (types.strMatching "/.+");
              default = null;
              description = "Runtime path to the enrollment key, or null for a pre-enrolled peer.";
            };
          };
        }));
      };

      config = mkIf (nodes != {}) {
        assertions =
          mapAttrsToList (resource: project: {
            assertion = distinct project;
            message = "NetBird clients sharing a host must have distinct ${resource}.";
          })
          resources;
        networking.firewall.interfaces = mkMerge (mapAttrsToList (_: node:
            genAttrs node.listenInterfaces (_: {allowedUDPPorts = [node.port];}))
          nodes);
        services.netbird = {
          useRoutingFeatures = mkIf (builtins.any (node: node.enableRouting) (builtins.attrValues nodes)) (lib.mkDefault "server");
          clients =
            mapAttrs (_: node: {
              inherit (node) interface port;
              openFirewall = lib.mkDefault false;
              openInternalFirewall = lib.mkDefault false;
              environment = environment node;
              config.ManagementURL = den.lib.niksos.netbirdManagementUrl node.managementUrl;
              login = {
                enable = node.setupKeyFile != null;
                inherit (node) setupKeyFile;
              };
            })
            nodes;
        };

        systemd.services = listToAttrs (mapAttrsToList (name: node: {
            name = "${config.services.netbird.clients.${name}.service.name}-login";
            value =
              {environment = environment node;}
              // lib.optionalAttrs (node.setupKeyFile != null) (
                den.lib.niksos.netbirdSetupLogin config.services.netbird.clients.${name} node.setupKeyFile
              );
          })
          nodes);
      };
    };
  };
}
