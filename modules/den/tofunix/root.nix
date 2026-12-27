{
  pkgs,
  tofunix,
}: {
  modules ? [],
  providerModules ? [],
  exports ? {},
}: let
  inherit (builtins) attrValues mapAttrs removeAttrs;
  inherit (pkgs.lib) getExe mkOption types;
  inherit (pkgs.callPackage tofunix {
    pkgs =
      pkgs
      // {
        nixpkgs-fmt = pkgs.writeShellScriptBin "nixpkgs-fmt" ''
          exec ${getExe pkgs.alejandra} --quiet "$@"
        '';
      };
  }) mkModule mkCli;
  mkProvider = import ./provider.nix {inherit pkgs tofunix;};
  providers =
    (pkgs.lib.evalModules {
      modules =
        [
          {
            _module.freeformType = types.attrsOf (types.submodule {
              options = {
                credentialRequirements = mkOption {
                  type = types.attrsOf (types.enum ["secret" "identifier"]);
                  default = {};
                  description = "OpenTofu input variable names and their runtime delivery requirements, never their values";
                };

                owner = mkOption {type = types.str;};
                repo = mkOption {type = types.str;};
                version = mkOption {type = types.str;};
                hash = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                };

                registry = mkOption {
                  type = types.str;
                  default = "registry.opentofu.org";
                };

                package = mkOption {
                  type = types.nullOr (types.functionTo types.package);
                  default = null;
                };

                mirror = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                };
              };
            });
          }
        ]
        ++ providerModules;
    }).config;
  plugins = map (provider: mkProvider (removeAttrs provider ["credentialRequirements"])) (attrValues providers);
  module = mkModule {
    sources = plugins;
    moduleConfig.imports = modules;
  };

  upstream = mkCli {inherit module plugins;};
  exporter = pkgs.writeShellScript "tofunix-export" ''
    set +x
    set -euo pipefail
    umask 077

    upstream=$1
    manifest=$2
    shift 2

    fail() { printf 'ToFunix export failed: %s\n' "$1" >&2; exit 1; }
    root=$(git rev-parse --show-toplevel)
    [[ $(pwd -P) == "$root" ]] || fail 'run export from the ToFunix repository root'

    safe_path() {
        local path=$root/$1
        [[ $(realpath -m -- "$path") == "$path" && $path == "$root/"* ]] || fail 'unsafe export destination'
        printf '%s' "$path"
    }

    sha() { sha256sum | cut -d ' ' -f1; }

    if (( $# == 0 )); then
        mapfile -t outputs < <(jq -r 'keys[]' "$manifest")
    else
        outputs=("$@")
    fi
    for output in "''${outputs[@]}"; do
        jq -e --arg output "$output" 'has($output)' "$manifest" >/dev/null || fail 'unknown output; select one declared by the deployment'
    done

    for output in "''${outputs[@]}"; do
        spec=$(jq -ce --arg output "$output" '.[$output]' "$manifest")
        value=$(
            "$upstream" output -json "$output" 2>/dev/null |
                jq -ce 'if type == "string" and length > 0 then . else empty end' 2>/dev/null
        ) || fail "$output: could not read a nonempty string from applied state"
        source=$(safe_path "$(jq -er .source <<< "$spec")") || exit
        secret=$(jq -er .secret <<< "$spec")

        work=$(mktemp -d)
        declare -a staged=() targets=()
        cleanup() {
            rm -rf -- "$work"
            if (( ''${#staged[@]} )); then rm -f -- "''${staged[@]}"; fi
        }
        trap cleanup EXIT

        changed=true
        if [[ -f $source ]]; then
            decrypted=false
            while IFS= read -r identity; do
                [[ -f $identity ]] || continue
                if current=$(age --decrypt -i "$identity" "$source" 2>/dev/null | jq -Rsc .); then
                    decrypted=true
                    if [[ $current == "$value" ]]; then changed=false; fi
                    break
                fi
            done < <(jq -r '.operators[].identity' <<< "$spec")
            [[ $decrypted == true ]] || fail "$output: no operator identity could decrypt the existing ciphertext"
        fi

        cipher=$source
        if [[ $changed == true ]]; then
            cipher=$work/source.age
            recipients=()
            while IFS= read -r recipient; do recipients+=(-r "$recipient"); done < <(jq -r '.operators[].pubkey' <<< "$spec")
            (( ''${#recipients[@]} )) || fail "$output: no operator recipients"
            printf "%s" "$value" | jq -j . | age --encrypt "''${recipients[@]}" > "$cipher" || fail "$output: operator encryption failed"
        fi
        source_hash=$(sha < "$cipher")

        stage() {
            local target=$1 temporary
            mkdir -p -- "''${target%/*}"
            temporary=$(mktemp -- "''${target%/*}/.tofunix-export.XXXXXX")
            staged+=("$temporary")
            targets+=("$target")
        }

        while IFS= read -r host; do
            recipient=$(jq -er .recipient <<< "$host")
            directory=$(jq -er .directory <<< "$host")
            recipient_hash=$(printf '%s' "$recipient" | sha)
            fingerprint=$(printf '%s%s' "$recipient_hash" "$source_hash" | sha)
            target=$(safe_path "$directory/''${fingerprint:0:32}-$secret.age") || exit
            if [[ ! -f $target ]]; then
                stage "$target"
                printf "%s" "$value" | jq -j . | age --encrypt -r "$recipient" > "''${staged[-1]}" || fail "$output: host encryption failed"
            fi
        done < <(jq -c '.hosts[]' <<< "$spec")

        if [[ $changed == true ]]; then
            stage "$source"
            cp -- "$cipher" "''${staged[-1]}"
        fi
        if (( ''${#staged[@]} )); then
            for i in "''${!staged[@]}"; do mv -fT -- "''${staged[i]}" "''${targets[i]}"; done
            printf '%s: exported\n' "$output"
        else
            printf '%s: unchanged\n' "$output"
        fi
        cleanup
        trap - EXIT
        unset value current
    done
  '';
  runner =
    if exports == {}
    then upstream
    else
      pkgs.writeShellScriptBin "tofunix" ''
        export_outputs() {
          PATH=${pkgs.lib.makeBinPath (with pkgs; [age coreutils git jq])}:$PATH \
            ${exporter} ${getExe upstream} ${pkgs.writeText "tofunix-exports.json" (builtins.toJSON exports)} "$@"
        }

        case "''${1:-}" in
          export)
            shift
            export_outputs "$@"
            ;;
          apply)
            for arg in "''${@:2}"; do
              case "$arg" in
                -h|--help|-help|-destroy|--destroy)
                  exec ${getExe upstream} "$@"
                  ;;
              esac
            done
            ${getExe upstream} "$@" || exit "$?"
            if ! export_outputs >&2; then
              printf '%s\n' 'OpenTofu apply succeeded, but Agenix export failed. Retry with: tofunix export' >&2
              exit 1
            fi
            ;;
          *)
            exec ${getExe upstream} "$@"
            ;;
        esac
      '';
in {
  inherit runner module providers;
  credentialRequirements = mapAttrs (_: provider: provider.credentialRequirements) providers;
  configuration = module.config.finalPackage;
}
