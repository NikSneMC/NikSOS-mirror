{
  den,
  lib,
  ...
}: let
  inherit (builtins) elem filter map;
  inherit (lib) mapAttrs mkForce mkOption optional types;

  inherit (import ./lib.nix {inherit lib;}) toBase64;
in {
  den = {
    attributes.nixBuilders = {
      description = "Build machines advertised to sibling clients";
      type = types.submodule {
        options = mapAttrs (_: type: mkOption {inherit type;}) (with types; {
          name = nonEmptyStr;
          hostKey = nonEmptyStr;
          systems = listOf str;
          supportedFeatures = listOf str;
          speedFactor = int;
          maxJobs = int;
        });
      };
    };

    schema.host.includes = with den.aspects; [builder-advertisement];

    aspects = {
      builder-advertisement.nixBuilders = {host, ...}:
        optional (host.builder.enable && host.hostKey != null) {
          inherit (host) name hostKey;
          inherit (host.builder) systems supportedFeatures speedFactor maxJobs;
        };

      builders = {host, ...}: {
        includes = with den.policies; [discover-builders];

        os = {nixBuilders, ...}: {
          nix = {
            distributedBuilds = true;

            buildMachines =
              nixBuilders
              |> filter (h: h.name != host.name)
              |> map (h: {
                hostName = h.name;
                inherit (h) systems maxJobs speedFactor supportedFeatures;
                protocol = "ssh-ng";
                sshUser = "builder";
                sshKey = "/etc/ssh/ssh_host_ed25519_key";
                publicHostKey = toBase64 "${h.hostKey}\n";
              });

            settings.max-jobs = mkForce 0;
          };
        };
      };
    };

    policies.discover-builders = {host, ...}: let
      inherit (den.lib.policy) pipe;

      client = host.name;
    in [
      (pipe.from "nixBuilders" [(pipe.collect ({host, ...}: elem client host.builder.clients))])
    ];
  };
}
