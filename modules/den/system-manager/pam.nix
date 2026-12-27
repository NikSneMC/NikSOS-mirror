{
  config,
  lib,
  nixosModulesPath,
  pkgs,
  utils,
  ...
}: let
  inherit (builtins) match toString;
  inherit (lib) all filterAttrs mapAttrs' nameValuePair mkIf concatMapStringsSep;

  upstream = import "${nixosModulesPath}/security/pam.nix" {inherit config lib pkgs utils;};
  inherit (config.security.pam) loginLimits;
in {
  options.security.pam = {inherit (upstream.options.security.pam) loginLimits;};

  config = {
    assertions = [
      {
        assertion =
          all (limit:
            match "@?[a-zA-Z0-9_][a-zA-Z0-9_.-]*" limit.domain
            != null
            && match "-?[a-zA-Z0-9_]+" (toString limit.value) != null)
          loginLimits;
        message = "Managed PAM limits require a named user or group and a single value.";
      }
    ];

    environment.etc =
      (config.security.pam.services
        |> filterAttrs (_: service: (service.text or null) != null)
        |> mapAttrs' (name: {text, ...}: nameValuePair "pam.d/${name}" {inherit text;}))
      // {
        "niksos/security/limits.conf" = mkIf (loginLimits != []) {
          text = concatMapStringsSep "\n" (limit: "${limit.domain} ${limit.type} ${limit.item} ${toString limit.value}") loginLimits + "\n";
        };
      };
  };
}
