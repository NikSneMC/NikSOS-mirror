{lib, ...}: let
  inherit (lib) mkOption types;

  urls = mkOption {type = types.listOf (types.strMatching "(https://[^[:space:]]+|http://localhost:[0-9]+(/[^[:space:]]*)?)");};
  endpoint = mkOption {type = types.strMatching "https://[^[:space:]]+";};
in {
  den.attributes = {
    oidcIssuers = {
      description = "Issuer metadata offered to OIDC clients, without runtime credentials";
      type = types.submodule {
        options = {
          issuer = endpoint;
          authorizationEndpoint = endpoint;
          tokenEndpoint = endpoint;
        };
      };
    };

    oidcClients = {
      description = "Public native application registrations exported to the enclosing deployment";
      type = types.submodule {
        options = {
          id = mkOption {type = types.strMatching "[a-z][a-z0-9_]*";};
          name = mkOption {type = types.nonEmptyStr;};
          redirects = urls;
          logoutRedirects = urls;
          origins = urls;
        };
      };
    };
  };
}
