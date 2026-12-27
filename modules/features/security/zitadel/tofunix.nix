{
  domain,
  userLoginMustBeDomain,
  users ? {},
}: {
  tofunix-provider = {
    zitadel = {
      credentialRequirements = {
        ZITADEL_ACCESS_TOKEN = "secret";
        ZITADEL_ORG_ID = "identifier";
      };

      owner = "zitadel";
      repo = "zitadel";
      version = "3.8.8";
      hash = "sha256-kHfCVeEat05nVdUr8bGf4BtqpdjxO8L1nLWUTjHT3pU=";
    };
  };

  tofunix = {oidcClients, ...}: {
    imports = [
      ({
        lib,
        ref,
        utils,
        ...
      }: let
        inherit (builtins) attrNames length listToAttrs map mapAttrs;
        inherit (lib) assertMsg filterAttrs nameValuePair optionalAttrs;
        inherit (utils) can quot regex;

        clients = oidcClients |> map (client: nameValuePair client.id client) |> listToAttrs;
      in
        assert assertMsg (length (attrNames clients) == length oidcClients && !(clients ? tofunix)) "Duplicate or reserved OIDC application ID"; {
          resource = {
            zitadel_human_user =
              mapAttrs (_: user: let
                profile = import ./user-profile.nix user;
              in
                {
                  org_id = ref.var.ZITADEL_ORG_ID;
                  user_name = user.username;
                  first_name = profile.firstName;
                  last_name = profile.lastName;
                  display_name = profile.displayName;
                  inherit (user) email;
                  lifecycle.prevent_destroy = true;
                }
                // optionalAttrs (profile.nickname != null) {nick_name = profile.nickname;}
                // optionalAttrs (profile.gender != null) {gender = profile.gender.provider;}
                // optionalAttrs (profile.preferredLanguage != null) {preferred_language = profile.preferredLanguage;}
                // optionalAttrs (profile.phone != null) {inherit (profile) phone;})
              users;

            zitadel_instance_member =
              mapAttrs (name: _: {
                user_id = ref.zitadel_human_user.${name}.id;
                roles = ["IAM_OWNER"];
                lifecycle.prevent_destroy = true;
              }) (filterAttrs (_: user: user.owner or false) users)
              // {
                tofunix = {
                  user_id = ref.zitadel_machine_user.tofunix.id;
                  roles = ["IAM_OWNER"];
                  lifecycle.prevent_destroy = true;
                };
              };

            zitadel_machine_user.tofunix = {
              org_id = ref.var.ZITADEL_ORG_ID;
              user_name = "tofunix";
              name = "tofunix";
              with_secret = false;
              lifecycle.prevent_destroy = true;
            };

            zitadel_domain_policy.organization = {
              org_id = ref.var.ZITADEL_ORG_ID;
              user_login_must_be_domain = userLoginMustBeDomain;
              validate_org_domains = true;
              smtp_sender_address_matches_instance_domain = false;
              lifecycle.prevent_destroy = true;
            };

            zitadel_project =
              mapAttrs (_: client: {
                org_id = ref.var.ZITADEL_ORG_ID;
                inherit (client) name;
                lifecycle.prevent_destroy = true;
              })
              clients;

            zitadel_application_oidc =
              mapAttrs (id: client: {
                org_id = ref.var.ZITADEL_ORG_ID;
                project_id = ref.zitadel_project.${id}.id;
                inherit (client) name;
                app_type = "OIDC_APP_TYPE_NATIVE";
                auth_method_type = "OIDC_AUTH_METHOD_TYPE_NONE";
                response_types = ["OIDC_RESPONSE_TYPE_CODE"];
                grant_types = ["OIDC_GRANT_TYPE_AUTHORIZATION_CODE" "OIDC_GRANT_TYPE_REFRESH_TOKEN"];
                redirect_uris = client.redirects;
                post_logout_redirect_uris = client.logoutRedirects;
                additional_origins = client.origins;
                skip_native_app_success_page = true;
                lifecycle.prevent_destroy = true;
              })
              clients;
          };

          variable = {
            ZITADEL_ACCESS_TOKEN = {
              type = "string";
              sensitive = true;
              ephemeral = true;
            };

            ZITADEL_ORG_ID = {
              type = "string";
              nullable = false;
              validation = {
                condition =
                  ref.var.ZITADEL_ORG_ID
                  |> regex (quot "^[0-9]+$")
                  |> can;
                error_message = "Provide the numeric ID of the existing Zitadel organization.";
              };
            };
          };

          provider.zitadel.default = {
            inherit domain;
            access_token = ref.var.ZITADEL_ACCESS_TOKEN;
          };

          output =
            lib.mapAttrs' (id: _:
              nameValuePair "${id}_client_id" {
                value = ref.zitadel_application_oidc.${id}.client_id;
                sensitive = true;
              })
            clients;
        })
    ];
  };
}
