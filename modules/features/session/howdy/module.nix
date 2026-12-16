{
  den.aspects.howdy.os = {
    config,
    pkgs,
    lib,
    ...
  }: let
    inherit (lib) mkForce;
  in {
    services = {
      howdy = {
        enable = true;
        control = "sufficient";

        package = pkgs.howdy.overrideAttrs (old: {
          # FIXME: Noctalia's PAM helper reserves stdout
          # for its binary protocol.
          postPatch =
            (old.postPatch or "")
            + ''
              substituteInPlace howdy/src/compare.py \
                --replace-fail 'import os' \
                  $'import os\nos.dup2(2, 1)'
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

          rules.auth.howdy.order =
            config.security.pam.services.login.rules.auth.unix.order + 1;
        };

        sudo.howdy.enable = true;
      };
    };
  };
}
