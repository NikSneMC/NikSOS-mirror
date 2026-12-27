{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption types mkMerge mkIf;
  inherit (config.niksos.netbird) bootstrap;
  inherit (bootstrap) interface domain;
  backend = config.niksos.netbird.controlPlane.backend;
  gatewayAcme =
    if backend == null
    then null
    else backend.gatewayAcme;
  gatewayCertificate =
    if backend != null && backend.gatewayCertificateDirectory != null
    then backend.gatewayCertificateDirectory
    else config.security.acme.certs.${domain}.directory;
  enable = config.services.netbird.server.enable;
  unit = "wireguard-${interface}.service";
  text = mkOption {type = types.nonEmptyStr;};
in {
  options.niksos.netbird = {
    bootstrap = mkOption {
      default = null;
      type = types.nullOr (types.submodule {
        options = {
          interface = text;
          domain = text;
          backendAddress = text;
        };
      });
    };
  };
  config = mkIf (bootstrap != null) (mkMerge [
    {services.netbird.server = {inherit domain;};}
    (mkIf (gatewayAcme != null) {
      services.nginx.virtualHosts.bootstrap-gateway-challenges = {
        listen = [
          {
            addr = bootstrap.backendAddress;
            port = 8080;
          }
        ];
        default = true;
        locations = {
          "^~ /.well-known/acme-challenge/".root = gatewayAcme.webroot;
          "/".return = "404";
        };
      };
      networking.firewall.interfaces.${interface}.allowedTCPPorts = [8080];
    })
    (mkIf enable {
      services.nginx.virtualHosts.${domain} = {
        onlySSL = true;
        listen = [
          {
            addr = bootstrap.backendAddress;
            port = 443;
            ssl = true;
          }
        ];
        locations."/management.ProxyService/".extraConfig =
          config.services.nginx.virtualHosts.${domain}.locations."/management.ManagementService/".extraConfig;
        sslCertificate = "${gatewayCertificate}/fullchain.pem";
        sslCertificateKey = "${gatewayCertificate}/key.pem";
      };

      systemd.services.nginx = {
        after = [unit];
        requires = [unit];
      };

      networking.firewall.interfaces.${interface}.allowedTCPPorts = [443];
    })
  ]);
}
