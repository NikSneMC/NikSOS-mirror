{
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption types;
  inherit (den.lib.niksos) mkCapability secretRef;

  roles = import ./roles.nix {
    inherit lib;
    inherit (den) aspects;
    inherit (den.lib.niksos) withSecrets;
  };

  required = type: mkOption {inherit type;};
  defaulted = type: default: mkOption {inherit type default;};
  nullable = type: defaulted (types.nullOr type) null;
  domain = required (types.strMatching "[a-zA-Z0-9.-]+");
  secret = required secretRef;
  acme = types.submodule {
    options = {
      email = required types.nonEmptyStr;
      webroot = required types.path;
    };
  };

  role = name: options:
    mkCapability {
      name = "netbird-${name}";
      inherit options;

      aspect = roles.${name};
    };
in {
  den.lib.niksos.netbirdAccess = {
    ingress = role "ingress" {
      gateway = domain;
      relayKey = secret;
      turnKey = secret;
      proxy = required (types.submodule {
        options = {
          address = required types.nonEmptyStr;
          interface = required types.nonEmptyStr;
          acmeEmail = required types.nonEmptyStr;
          backend = required types.nonEmptyStr;
          routes = defaulted (types.attrsOf (types.submodule {
            options = {
              upstream = required types.nonEmptyStr;
              challengeHost = nullable types.str;
            };
          })) {};
          relayTlsPort = nullable types.port;
          relayHostname = nullable types.str;
          blindForward = nullable (types.submodule {
            options = {
              httpPort = required types.port;
              httpsPort = required types.port;
            };
          });
        };
      });

      relayPorts =
        defaulted (types.submodule {
          options = {
            from = required types.port;
            to = required types.port;
          };
        }) {
          from = 49160;
          to = 49259;
        };
    };

    backend = role "backend" {
      gateway = domain;
      relayKey = secret;
      turnKey = secret;
      datastoreKey = secret;
      clientIdFile = required types.path;
      oidcClientId = nullable secretRef;
      container = nullable types.attrs;
      bootstrap = nullable (types.submodule {
        options = {
          interface = required types.nonEmptyStr;
          backendAddress = required types.nonEmptyStr;
        };
      });

      gatewayCertificateDirectory = nullable types.path;
      gatewayAcme = nullable acme;
    };

    exit = args:
      (role "exit" {
        gateway = domain;
        setupKey = secret;
        peerName = nullable types.str;
        instance = defaulted types.nonEmptyStr "netbird";
        listenInterfaces = defaulted (types.listOf types.str) [];
        enableRouting = defaulted types.bool false;
        port = nullable types.port;
      }) (args // {instanceName = args.instance or "netbird";});
    transit = role "transit" {
      gateway = domain;
      settings = required types.attrs;
      entryKey = secret;
      upstreamKey = secret;
      directPrefixSource = nullable types.attrs;
    };
  };
}
