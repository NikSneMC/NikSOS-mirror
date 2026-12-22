{den, ...}: let
  names = ["cloudflare-dns"];
in {
  niksos.agenixRules = den.lib.niksos.mkAgenixRules names (with den.hosts.x86_64-linux; [nakama]);

  den.aspects.acme = {
    nixos = {config, ...}: {
      niksos.requiredAgenixSecrets = names;

      security.acme = {
        acceptTerms = true;

        defaults = {
          email = "acme@niksne.ru";
          dnsProvider = "cloudflare";
          dnsResolver = "1.1.1.1:53";
          environmentFile = config.age.secrets.cloudflare-dns.path;
        };
      };
    };
  };
}
