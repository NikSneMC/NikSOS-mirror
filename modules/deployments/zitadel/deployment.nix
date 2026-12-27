{
  host,
  domain,
  users,
  initialAdmin,
  masterKey ? null,
  userLoginMustBeDomain ? false,
  listenPort ? 8443,
  challenge ? null,
  interface ? null,
  clientIds ? {},
}: {
  targets = [host];
  domains = [domain];
  exports = clientIds;

  provision = {den, ...}:
    den.lib.niksos.zitadelOrgPolicy {
      inherit domain users userLoginMustBeDomain;
    };

  bind = {
    den,
    lib,
    ...
  }: {on, ...}: let
    inherit (den.lib.niksos) acmeCertificate zitadelIdentity;
  in
    on host {
      includes = [
        (acmeCertificate {inherit domain challenge;})
        (zitadelIdentity {inherit domain listenPort initialAdmin masterKey;})
      ];

      os = lib.optionalAttrs (interface != null) {
        networking.firewall.interfaces.${interface}.allowedTCPPorts = [listenPort];
      };
    } (lib.optional (masterKey != null) masterKey);
}
