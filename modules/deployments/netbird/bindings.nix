site: {
  den,
  lib,
  system,
  ...
}: {
  host,
  on,
}: let
  inherit (builtins) attrValues concatLists head;
  inherit (lib) assertMsg mapAttrsToList optional optionals splitString;
  inherit (den.lib.policy) pipe;
  inherit (den.lib.niksos) netbirdAccess wireguardBootstrap withSecrets;
  inherit (site) gateway acmeEmail ingress backend bootstrap secrets;
  hosts = den.hosts.${system};
  routes = site.routes or {};
  listener = "netbird_public_tls_upstream";

  request = domain: address: port: {
    inherit listener domain;
    target = {inherit address port;};
  };

  webroot = "/var/lib/netbird-acme-challenges";
  upstream = bootstrap.dialer.address |> splitString "/" |> head;
  address = hosts.${ingress.host}.addrs.public.${ingress.interface};

  pairs = wireguardBootstrap {
    inherit (bootstrap) interface;
    host = bootstrap.listener;
    guest = bootstrap.dialer;
    endpointAddress = address;
    listenInterface = ingress.interface;
  };

  placement = import ./placement.nix {inherit lib;} site;
  inherit (placement) enrolls enrolledExits;

  discoverIssuer = optionals (host.name == backend.host && site ? issuerHost) [
    (pipe.from "oidcClients" [pipe.expose])
    (pipe.from "oidcIssuers" [(pipe.collect ({host, ...}: host.name == site.issuerHost))])
  ];

  roles =
    assert assertMsg ((site ? issuerHost) != (site ? issuer)) "Select one OIDC issuer host or external issuer";
    assert assertMsg (site.auto or null == null || site.auto.host == ingress.host) "NetBird transit requires the ingress host";
    assert assertMsg (site.auto or null == null || enrolls site.auto.entryKey == enrolls site.auto.upstreamKey) "Declare both setup keys for NetBird transit";
      [
        (on ingress.host pairs.listener [bootstrap.listener.key])
        (on backend.host pairs.dialer [bootstrap.dialer.key])
        (on ingress.host (netbirdAccess.ingress {
          inherit gateway;
          proxy = {
            inherit address acmeEmail;
            inherit (ingress) interface;
            blindForward = ingress.blindForward or null;
            relayTlsPort = ingress.relayTlsPort or null;
            relayHostname = ingress.relayCertificate.domain or null;
            backend = upstream;
            routes =
              builtins.mapAttrs (_: route: {
                upstream = "${
                  if route.local
                  then "127.0.0.1"
                  else upstream
                }:${toString route.port}";
                challengeHost =
                  if route.local
                  then null
                  else "${upstream}:8080";
              })
              routes;
          };

          relayKey = secrets.relay;
          turnKey = secrets.turn;
        }) (with secrets; [relay turn]))
        (on backend.host (netbirdAccess.backend {
          inherit gateway;
          clientIdFile = backend.clientIdFile or "/var/lib/netbird-oidc/client-id";
          oidcClientId = secrets.oidcClientId or null;
          relayKey = secrets.relay;
          turnKey = secrets.turn;
          datastoreKey = secrets.datastore;

          gatewayAcme = {
            email = acmeEmail;
            inherit webroot;
          };

          bootstrap = {
            inherit (bootstrap) interface;
            backendAddress = upstream;
          };
        }) (attrValues secrets))
      ]
      ++ optional (ingress ? blindForward) (on backend.host {
        includes = [
          (den.lib.niksos.tlsPassthrough {
            inherit listener;
            inherit (bootstrap) interface;
            address = upstream;
            port = ingress.blindForward.httpsPort;
          })
        ];

        ingressRequests =
          [
            (request gateway upstream 443)
          ]
          ++ mapAttrsToList (domain: route: request domain upstream route.port) routes
          ++ optional (site ? reverseProxy) (request ".${site.reverseProxy.domain}" "127.0.0.1" site.reverseProxy.port);
      } [])
      ++ optional (site ? reverseProxy) (let
        inherit (site.reverseProxy) domain environment port;
      in
        on backend.host {
          os = withSecrets {proxy = environment;} ({paths, ...}: {
            niksos.netbird.reverseProxy = {
              inherit domain port;

              privateServices = site.reverseProxy.privateServices or false;
              managementUrl = "https://${gateway}";
              environmentFile = paths.proxy;
            };
          });

          includes = with den.aspects; [netbird-reverse-proxy];
        } [environment])
      ++ optional (ingress ? relayCertificate) (let
        inherit (ingress.relayCertificate) domain dnsProvider environment;
      in
        on ingress.host {
          os = withSecrets {relayAcme = environment;} ({paths, ...}: {
            security.acme = {
              acceptTerms = true;

              certs.${domain} = {
                inherit dnsProvider;
                email = acmeEmail;
                environmentFile = paths.relayAcme;
                group = "nginx";
                reloadServices = ["nginx.service"];
              };
            };
          });
        } [environment])
      ++ optionals (ingress ? relayTlsPort) (let
        relayAddress = "rels://${ingress.relayCertificate.domain or gateway}:${toString ingress.relayTlsPort}";
      in [
        (on ingress.host {
          os = {
            niksos.netbird.controlPlane.relay.exposedAddress = relayAddress;
          };
        } [])
        (on backend.host {
          os = {
            niksos.netbird.controlPlane.backend.relayAddress = relayAddress;
          };
        } [])
      ])
      ++ optional (backend ? dnsDomain) (on backend.host {
        os = {
          services.netbird.server.management.dnsDomain = backend.dnsDomain;
        };
      } [])
      ++ optional (site ? issuer) (on backend.host {oidcIssuers = site.issuer;} [])
      ++ mapAttrsToList (_: exit:
        on exit.host (netbirdAccess.exit {
          inherit gateway;
          inherit (exit) setupKey;
          peerName = exit.peer;
          enableRouting = true;
          instance = exit.instance or "netbird";
          port = exit.port or null;
        }) [exit.setupKey])
      enrolledExits
      ++ optional (site.lan or null != null) (on site.lan.host {
        includes = with den.aspects; [forwarding];

        os = {
          niksos.forwarding.ipv6 = true;
        };
      } [])
      ++ optional placement.lan (on site.lan.host (netbirdAccess.exit {
        inherit gateway;
        inherit (site.lan) listenInterfaces setupKey;
        peerName = site.lan.peer;
        instance = site.lan.instance or "netbird";
        port = site.lan.port or null;
      }) [site.lan.setupKey])
      ++ optional placement.transit (on site.auto.host (netbirdAccess.transit {
        inherit gateway;
        inherit (site.auto) entryKey upstreamKey;
        directPrefixSource = site.auto.directPrefixSource or null;
        settings =
          site.auto.settings
          // {
            managementAddress = address;
            uplink = ingress.interface;
          };
      }) (with site.auto; [entryKey upstreamKey]));
in
  discoverIssuer ++ concatLists roles
