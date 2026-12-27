{
  den,
  inputs,
  ...
}: {
  flake-file.inputs = {
    iets.url = "github:NikSneMC/iets/usable";
    # iets.url = "github:numtide/iets"; # FIXME: https://github.com/numtide/iets/pull/886
  };

  den.aspects.iets = {
    nixos = {pkgs, ...}: {
      niksos.caches."cache.numtide.com" = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";

      imports = [inputs.iets.nixosModules.default];

      iets.classic = {
        enable = true;
        nix = pkgs.nixVersions.latest;
      };
    };

    includes = [
      (den.lib.policy.when ({hasAspect, ...}: hasAspect den.aspects.direnv) {
        nixos = {
          iets.direnv.enable = true;
        };
      })
    ];

    homeManager = {pkgs, ...}: {
      xdg.configFile."iets/iets.toml".source = let
        tomlFormat = pkgs.formats.toml {};
      in
        tomlFormat.generate "iets-config" {
          pure = false;
          quiet-fallback = true;
        };
    };
  };
}
