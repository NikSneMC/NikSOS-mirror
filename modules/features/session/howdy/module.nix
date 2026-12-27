{
  den.aspects.howdy = {
    os = {
      config,
      pkgs,
      lib,
      ...
    }: let
      inherit (lib) escapeShellArg mkForce;
    in {
      services = {
        howdy = {
          enable = true;
          control = "sufficient";

          package = pkgs.howdy.overrideAttrs (old: {
            postPatch = let
              setcred = result:
                escapeShellArg
                # c
                ''
                  PAM_EXTERN auto pam_sm_setcred(pam_handle_t *pamh, int flags, int argc,
                                                 const char **argv) -> int {
                    return ${result};
                  }
                '';
            in
              (old.postPatch or "")
              +
              # sh
              ''
                # FIXME: Noctalia's PAM helper reserves stdout
                # for its binary protocol.
                substituteInPlace howdy/src/compare.py \
                  --replace-fail 'import os' \
                    $'import os\nos.dup2(2, 1)'
                # SAFETY: Howdy owns no credentials to install. This no-op runs
                # separately from authentication and cannot approve a face match.
                substituteInPlace howdy/src/pam/main.cc \
                  --replace-fail ${setcred "PAM_IGNORE"} ${setcred "PAM_SUCCESS"}
              '';
          });
        };

        linux-enable-ir-emitter.enable = true;
      };

      security.pam = {
        howdy.enable = false;

        services = {
          login = {
            allowNullPassword = mkForce false;
            howdy.enable = true;

            rules.auth = {
              howdy.order = config.security.pam.services.login.rules.auth.unix.order + 1;
            };
          };

          sudo.howdy.enable = true;
        };
      };
    };
  };
}
