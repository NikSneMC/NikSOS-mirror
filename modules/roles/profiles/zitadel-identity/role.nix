{
  den,
  lib,
}: let
  inherit (lib) mkIf optional optionalAttrs optionalString;
  inherit (den) aspects;
  inherit (den.lib.niksos) withSecrets;
  domainUrl = domain: "https://${domain}";
in
  {
    domain,
    listenPort,
    masterKey ? null,
    certificateDirectory ? null,
    adminEnvironmentFile ? null,
    initialAdmin ? null,
  }: {
    includes = with aspects; [zitadel];

    certificateRequests = optional (certificateDirectory == null) {
      inherit domain;
      service = "zitadel";
    };

    oidcIssuers = {
      issuer = domainUrl domain;
      authorizationEndpoint = "${domainUrl domain}/oauth/v2/authorize";
      tokenEndpoint = "${domainUrl domain}/oauth/v2/token";
    };

    os =
      withSecrets (
        if masterKey == null
        then {}
        else {master = masterKey;}
      ) ({
        config,
        paths,
        pkgs,
        ...
      }: let
        managedCertificate = certificateDirectory == null;
        certs =
          if managedCertificate
          then config.niksos.certificateDirectories.${domain}
          else certificateDirectory;
        generatePassword = initialAdmin != null && adminEnvironmentFile == null;
        generateMaster = masterKey == null;
        generate = generateMaster || generatePassword;
        state = "/var/lib/zitadel-bootstrap";
        masterKeyFile =
          if generateMaster
          then "${state}/master.key"
          else paths.master;
        environmentFile =
          if generatePassword
          then "${state}/initial.env"
          else adminEnvironmentFile;
      in
        {
          niksos.zitadel.identity = {
            inherit domain listenPort masterKeyFile;
            tls = {
              certificateFile = "${certs}/fullchain.pem";
              privateKeyFile = "${certs}/key.pem";
            };
          };

          services.zitadel.steps.FirstInstance = mkIf (initialAdmin != null) initialAdmin;
          systemd.services = {
            zitadel-bootstrap = mkIf generate {
              requiredBy = ["zitadel.service"];
              before = ["zitadel.service"];
              serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
                User = config.services.zitadel.user;
                Group = config.services.zitadel.group;
                StateDirectory = "zitadel-bootstrap";
                StateDirectoryMode = "0700";
              };

              script = ''
                umask 077
                ${optionalString generateMaster ''
                  if ! test -s ${masterKeyFile}; then
                    ${pkgs.openssl}/bin/openssl rand -hex 16 | tr -d '\n' > ${masterKeyFile}
                  fi
                ''}
                ${optionalString generatePassword ''
                  if ! test -s ${environmentFile}; then
                    printf 'ZITADEL_FIRSTINSTANCE_ORG_HUMAN_PASSWORD=Init1!%s\n' "$(${pkgs.openssl}/bin/openssl rand -hex 20)" > ${environmentFile}
                  fi
                ''}
              '';
            };

            zitadel = mkIf (environmentFile != null) {serviceConfig.EnvironmentFile = environmentFile;};
          };
        }
        // optionalAttrs (masterKey != null && masterKey ? age) {age.secrets.${masterKey.age}.owner = "zitadel";});
  }
