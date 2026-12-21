{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (builtins) toString attrNames readDir baseNameOf;
  inherit (lib) escapeShellArgs mkOption mkMerge mkIf genAttrs;
  inherit (lib.types) listOf package lines;

  packages = config.services.udev.packages;
  rules = pkgs.runCommand "niksos-udev-rules" {} ''
    mkdir -p "$out"
    for package in ${escapeShellArgs (map toString packages)}; do
      for rule in "$package"/{etc,lib}/udev/rules.d/*.rules; do
        [ -f "$rule" ] || continue
        name="''${rule##*/}"
        dest="$out/$name"
        if [ -L "$dest" ]; then
          if ! cmp -s "$rule" "$dest"; then
            printf 'Conflicting managed udev rule: %s\n' "$name" >&2
            exit 1
          fi
        else
          ln -s "$rule" "$dest"
        fi
      done
    done
  '';
in {
  options.services.udev.packages = mkOption {
    type = listOf package;
    default = [];
    description = "Packages providing individual rules for the parent OS's udev daemon.";
  };

  options.services.udev.extraRules = mkOption {
    type = lines;
    default = "";
    description = "Additional managed udev rules, separate from the parent OS rules.";
  };

  config = mkMerge [
    (mkIf (packages != []) {
      environment.etc = genAttrs (map (name: "udev/rules.d/${name}") (attrNames (readDir "${rules}"))) (target: {
        source = "${rules}/${baseNameOf target}";
      });
    })
    (mkIf (config.services.udev.extraRules != "") {
      environment.etc."udev/rules.d/99-niksos-local.rules".text = config.services.udev.extraRules;
    })
  ];
}
