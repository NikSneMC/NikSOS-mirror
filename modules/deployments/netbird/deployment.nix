{lib}: site: let
  inherit (builtins) any attrValues map mapAttrs;
  inherit (lib) filterAttrs mapAttrs' nameValuePair optional optionalAttrs;
  inherit (site) ingress backend;

  upstreamPolicy = import ./exit-policy.nix;
  directExitPolicy = import ./direct-exit-policy.nix;
  managedUsers = site.managedUsers or {};
  propagate = any (user: user.autoGroups != []) (attrValues managedUsers);
  hasTransit = site.auto or null != null;
  exits =
    filterAttrs (_: exit: exit ? route) site.exits
    // optionalAttrs (hasTransit && site.auto.advertise) {
      auto = site.auto // {route.network = "0.0.0.0/0";};
    };
in {
  targets =
    [ingress.host backend.host]
    ++ map (exit: exit.host) (attrValues site.exits)
    ++ optional (site.lan or null != null) site.lan.host
    ++ optional hasTransit site.auto.host
    ++ optional (site ? issuerHost) site.issuerHost;

  domains =
    [site.gateway]
    ++ optional (site ? reverseProxy) site.reverseProxy.domain
    ++ optional (ingress ? relayCertificate) ingress.relayCertificate.domain;

  exports = mapAttrs' (secret: _: nameValuePair "netbird_setup_key_${secret}" secret) (site.setupKeys or {});
  bind = import ./bindings.nix site;
  provision = {den, ...}:
    den.lib.niksos.netbirdPolicy {
      inherit managedUsers;

      providerAlias = site.accountName or "default";
      groups = site.groups or {};
      policies = site.policies or {};
      networkRange = site.networkRange or null;
      managedPeers = site.managedPeers or {};
      accountSettings =
        (site.accountSettings or {})
        // optionalAttrs (exits != {} || propagate) {
          groups_propagation_enabled = true;
        };
      setupKeys = site.setupKeys or {};
      accountName = site.accountName or "default";
      managementUrl = "https://${site.gateway}";
      routeSets =
        mapAttrs directExitPolicy exits
        // optionalAttrs hasTransit {auto-upstream = upstreamPolicy site;}
        // (site.routeSets or {});
    };
}
