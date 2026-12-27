{
  den.aspects.forwarding = {
    os = {
      config,
      lib,
      ...
    }: let
      inherit (lib) mkIf mkMerge mkOption types;
      cfg = config.niksos.forwarding;
    in {
      options.niksos.forwarding = {
        ipv4 = mkOption {
          type = types.bool;
          default = true;
          description = "Enable IPv4 packet forwarding in the host network namespace.";
        };
        ipv6 = mkOption {
          type = types.bool;
          default = false;
          description = "Enable IPv6 packet forwarding in the host network namespace.";
        };
      };

      config.boot.kernel.sysctl = mkMerge [
        (mkIf cfg.ipv4 {"net.ipv4.conf.all.forwarding" = true;})
        (mkIf cfg.ipv6 {"net.ipv6.conf.all.forwarding" = true;})
      ];
    };
  };
}
