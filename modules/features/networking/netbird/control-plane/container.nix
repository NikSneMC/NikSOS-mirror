{backend}: {
  config,
  options,
  lib,
  ...
}: let
  inherit (builtins) attrValues concatLists length match listToAttrs;
  inherit (lib) mkOption types mergeAttrsList mapAttrsToList mapAttrs' nameValuePair filter unique mkIf mkMerge mapAttrs genAttrs optionalAttrs;
  cfg = config.niksos.netbird.controlPlane;
  deployments = attrValues cfg.containers;
  text = mkOption {type = types.nonEmptyStr;};
  ports = {
    gateway = 443;
    challenges = 8080;
  };
  exposedPorts = site:
    if site.backend.gatewayAcme != null
    then ports
    else {inherit (ports) gateway;};
  proxyUnits = mergeAttrsList (mapAttrsToList (name: site:
      mapAttrs' (label: port:
        nameValuePair "${name}-${label}" {
          listen = "${site.listenAddress}:${toString port}";
          target = "${site.address}:${toString port}";
          inherit (site) listenUnit listenInterface;
          upstreamUnit = "container@${name}.service";
        })
      (exposedPorts site))
    cfg.containers);
  secretFields = ["turnSecretFile" "relaySecretFile" "datastoreKeyFile"];
  secretPath = field: "/run/backend-secrets/${field}";
in {
  imports = [(import ./tcp-socket-proxy.nix {listeners = proxyUnits;})];

  options.niksos.netbird.controlPlane.containers = mkOption {
    default = {};
    description = "Isolated NetBird deployments keyed by NixOS container name.";
    type = types.attrsOf (types.submodule {
      options = {
        address = text;
        hostAddress = text;
        listenAddress = text;
        listenInterface = text;
        listenUnit = text;
        stateVersion = text;
        backend = mkOption {inherit (options.niksos.netbird.controlPlane.backend) type;};
      };
    });
  };

  config = {
    assertions = let
      addresses = concatLists (map (site: [site.address site.hostAddress site.listenAddress]) deployments);
      hostBackend =
        if cfg.backend == null
        then []
        else [cfg.backend];
      backends = hostBackend ++ map (site: site.backend) deployments;
      domains = map (site: site.domain) (filter (site: site != null) backends);
    in
      [
        {
          assertion = length addresses == length (unique addresses);
          message = "NetBird containers on one host need distinct guest, host, and ingress addresses.";
        }
        {
          assertion = length domains == length (unique domains);
          message = "Independent NetBird backends on one host cannot share gateway domains.";
        }
      ]
      ++ mapAttrsToList (name: site: {
        assertion = match "[a-zA-Z0-9-]{1,12}" name != null && site.backend != null && (site.backend.gatewayAcme != null || site.backend.gatewayCertificateDirectory != null);
        message = "A containerized NetBird deployment requires a valid container name and either ACME or a supplied gateway certificate.";
      })
      cfg.containers;
    networking = mkIf (cfg.containers != {}) {
      firewall.interfaces = mkMerge (map (site: {
          ${site.listenInterface}.allowedTCPPorts = attrValues (exposedPorts site);
        })
        deployments);
      nat = {
        enable = true;
        internalInterfaces = mapAttrsToList (name: _: "ve-${name}") cfg.containers;
      };
    };
    containers =
      mapAttrs (_: site: {
        autoStart = true;
        privateNetwork = true;
        inherit (site) hostAddress;
        localAddress = site.address;
        bindMounts =
          listToAttrs (map (field:
              nameValuePair (secretPath field) {
                hostPath = site.backend.${field};
                isReadOnly = true;
              })
            secretFields)
          // optionalAttrs (site.backend.gatewayCertificateDirectory != null) {
            ${site.backend.gatewayCertificateDirectory}.isReadOnly = true;
          };
        config = {config, ...}: let
          inherit (site.backend) domain gatewayAcme gatewayCertificateDirectory;
          certificate =
            if gatewayCertificateDirectory != null
            then gatewayCertificateDirectory
            else config.security.acme.certs.${domain}.directory;
        in {
          imports = [backend];
          system.stateVersion = site.stateVersion;
          networking.firewall.allowedTCPPorts = attrValues (exposedPorts site);
          niksos.netbird.controlPlane.backend = site.backend // genAttrs secretFields secretPath;
          services = {
            nginx.virtualHosts = {
              ${domain} = {
                onlySSL = true;
                listen = [
                  {
                    addr = site.address;
                    port = ports.gateway;
                    ssl = true;
                  }
                ];
                sslCertificate = "${certificate}/fullchain.pem";
                sslCertificateKey = "${certificate}/key.pem";
              };
              backend-challenges = mkIf (gatewayAcme != null) {
                listen = [
                  {
                    addr = site.address;
                    port = ports.challenges;
                  }
                ];
                locations = {
                  "^~ /.well-known/acme-challenge/".root = gatewayAcme.webroot;
                  "/".return = "404";
                };
              };
            };
          };
        };
      })
      cfg.containers;
  };
}
