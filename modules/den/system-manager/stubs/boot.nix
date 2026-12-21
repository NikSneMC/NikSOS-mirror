systemManagerSource: {
  config,
  lib,
  nixosModulesPath,
  pkgs,
  ...
}: let
  inherit (builtins) removeAttrs;
  inherit (lib) mkOption optional concatStringsSep attrNames;
  inherit (lib.types) listOf str bool attrsOf raw oneOf int;
  upstreamPath = "${systemManagerSource}/nix/modules/upstream/nixpkgs";
  upstream = import upstreamPath {inherit nixosModulesPath lib pkgs;};
  mkList = description:
    mkOption {
      type = listOf str;
      default = [];
      inherit description;
    };
  inherit (config) boot;
  requirements = boot.kernelModules != [] || boot.blacklistedKernelModules != [] || boot.kernel.sysctl != {};
in {
  disabledModules = [upstreamPath];
  inherit (upstream) imports;

  options =
    (removeAttrs upstream.options ["boot"])
    // {
      services =
        upstream.options.services
        // {
          displayManager = removeAttrs upstream.options.services.displayManager ["hiddenUsers"];
        };
      boot = {
        kernelPackages.kernel.features.ia32Emulation = mkOption {
          type = bool;
          default = false;
          description = "Whether the parent kernel supports running 32-bit x86 binaries.";
        };
        binfmt = {
          emulatedSystems = mkList "Systems supported by the parent OS's binfmt handlers.";
          registrations = mkOption {
            type = attrsOf raw;
            default = {};
            description = "Kernel binary format registrations are owned by the parent OS.";
          };
        };
        kernelModules = mkList "Kernel modules requested by managed services; the parent OS loads them.";
        blacklistedKernelModules = mkList "Kernel module exclusions requested by managed services; the parent OS owns its module policy.";
        kernel.sysctl = mkOption {
          type = attrsOf (oneOf [bool int str]);
          default = {};
          description = "Kernel tuning requested by managed services; the parent OS owns its sysctl policy.";
        };
      };
    };

  config.assertions = [
    {
      assertion = boot.binfmt.registrations == {};
      message = "System Manager cannot install binfmt registrations; configure them on the parent OS.";
    }
  ];

  config.warnings = optional requirements ''
    Confirm these requirements on the parent OS. System Manager will not change its kernel configuration.
    Kernel modules: ${concatStringsSep ", " boot.kernelModules}
    Module exclusions: ${concatStringsSep ", " boot.blacklistedKernelModules}
    Sysctls: ${concatStringsSep ", " (attrNames boot.kernel.sysctl)}
  '';
}
