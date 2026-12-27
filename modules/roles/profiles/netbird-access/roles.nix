{
  lib,
  aspects,
  withSecrets,
}: let
  inherit (builtins) length head removeAttrs;
  inherit (lib) assertMsg mkIf optionalAttrs;

  domainUrl = domain: "https://${domain}";
in {
  ingress = {
    gateway,
    proxy,
    relayKey,
    turnKey,
    relayPorts ? {
      from = 49160;
      to = 49259;
    },
  }: {
    includes = with aspects; [netbird-control-plane];

    os =
      withSecrets {
        turn = turnKey;
        relay = relayKey;
      } ({paths, ...}:
        {
          niksos.netbird.controlPlane = {
            ingress = proxy // {inherit gateway;};
            relay = {
              domain = gateway;
              secretFile = paths.relay;
            };

            turn = {
              inherit (proxy) address interface;
              inherit relayPorts;
              domain = gateway;
              secretFile = paths.turn;
            };
          };
        }
        // optionalAttrs (turnKey ? age) {age.secrets.${turnKey.age}.owner = "turnserver";});
  };

  backend = {
    gateway,
    relayKey,
    turnKey,
    datastoreKey,
    clientIdFile,
    oidcClientId ? null,
    container ? null,
    bootstrap ? null,
    gatewayCertificateDirectory ? null,
    gatewayAcme ? null,
  }: {
    includes = with aspects; [netbird-control-plane];

    oidcClients = {
      id = "netbird";
      name = "NetBird";
      redirects = ["https://${gateway}/oidc/callback" "https://${gateway}/oidc/silent-callback" "http://localhost:53000" "http://localhost:53000/callback"];
      logoutRedirects = ["https://${gateway}/"];
      origins = ["https://${gateway}"];
    };

    os = {oidcIssuers, ...}: let
      provider = assert assertMsg (length oidcIssuers == 1) "NetBird ${gateway} requires exactly one OIDC issuer"; head oidcIssuers;
    in {
      imports = [
        (withSecrets ({
            turn = turnKey;
            relay = relayKey;
            datastore = datastoreKey;
          }
          // (
            if oidcClientId == null
            then {}
            else {clientId = oidcClientId;}
          )) ({
          config,
          paths,
          ...
        }: let
          backend = {
            inherit (provider) issuer;
            inherit gatewayCertificateDirectory gatewayAcme;
            domain = gateway;
            relaySecretFile = paths.relay;
            turnSecretFile = paths.turn;
            datastoreKeyFile = paths.datastore;
            oidc = {
              clientIdFile = paths.clientId or clientIdFile;
              inherit (provider) authorizationEndpoint tokenEndpoint;
            };
          };
        in {
          systemd.services = mkIf (oidcClientId != null && oidcClientId ? age && container == null) {
            netbird-management.restartTriggers = [config.age.secrets.${oidcClientId.age}.file];
            netbird-oidc-dashboard.restartTriggers = [config.age.secrets.${oidcClientId.age}.file];
          };

          niksos.netbird =
            {
              controlPlane =
                if container == null
                then {inherit backend;}
                else {containers.${container.name} = (removeAttrs container ["name"]) // {inherit backend;};};
            }
            // optionalAttrs (bootstrap != null) {bootstrap = bootstrap // {domain = gateway;};};
        }))
      ];
    };
  };

  exit = {
    gateway,
    setupKey,
    peerName ? null,
    instance ? "netbird",
    listenInterfaces ? [],
    enableRouting ? false,
    port ? null,
  }: {
    includes = with aspects; [netbird-exit-node];

    os = withSecrets {setup = setupKey;} ({paths, ...}: {
      niksos.netbird.exitNodes.${instance} =
        {
          inherit listenInterfaces enableRouting;
          managementUrl = domainUrl gateway;
          setupKeyFile = paths.setup;
        }
        // optionalAttrs (peerName != null) {inherit peerName;}
        // optionalAttrs (port != null) {inherit port;};
    });
  };

  transit = {
    gateway,
    settings,
    entryKey,
    upstreamKey,
    directPrefixSource ? null,
  }: {
    includes = with aspects; [netbird-hop-node];

    os =
      withSecrets {
        entry = entryKey;
        upstream = upstreamKey;
      } ({
        pkgs,
        paths,
        ...
      }: {
        niksos.netbird.isolatedTransit =
          settings
          // {
            managementDomain = gateway;
            entryLeg = settings.entryLeg // {setupKeyFile = paths.entry;};
            upstreamLeg = settings.upstreamLeg // {setupKeyFile = paths.upstream;};
            directPrefixFile =
              if directPrefixSource == null
              then null
              else pkgs.fetchurl directPrefixSource;
          };
      });
  };
}
