{
  host,
  domain,
  token,
  provisionUsers ? false,
}: {
  targets = [host];
  externalId = name: ref: toString ref.zitadel_human_user.${name}.id;

  bind = {den, ...}: {on, ...}:
    on host {
      os = den.lib.niksos.withSecrets {profileToken = token;} ({
        lib,
        paths,
        pkgs,
        ...
      }: {
        services.netbird.server.management = {
          package = lib.mkIf provisionUsers (pkgs.netbird-management.overrideAttrs (old: {
            pnpmDeps = null;
            patches =
              (old.patches or [])
              ++ [
                ./patches/management-provision.patch
                ./patches/zitadel-provision.patch
              ];
          }));

          settings.IdpManagerConfig = {
            ManagerType = "zitadel";
            ExtraConfig = {
              ManagementEndpoint = "https://${domain}/management/v1";
              PAT._secret = paths.profileToken;
            };
          };
        };
      });
    } [token];

  provision = _: {
    tofunix = {ref, ...}: {
      resource = {
        zitadel_machine_user.netbird = {
          org_id = ref.var.ZITADEL_ORG_ID;
          user_name = "netbird";
          name = "NetBird profile lookup";
          with_secret = false;
          lifecycle.prevent_destroy = true;
        };

        zitadel_org_member.netbird = {
          org_id = ref.var.ZITADEL_ORG_ID;
          user_id = ref.zitadel_machine_user.netbird.id;
          roles = ["ORG_OWNER_VIEWER"];
        };
      };
    };
  };
}
