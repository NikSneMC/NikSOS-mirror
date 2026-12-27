{
  pkgs,
  tofunix,
}: {
  mirror ? null,
  package ? null,
  registry ? "registry.opentofu.org",
  owner,
  repo,
  version,
  hash ? null,
}: let
  inherit (builtins) fromJSON match readFile;
  inherit (pkgs.lib) escapeShellArgs;
  inherit (pkgs.go) GOOS GOARCH;
  inherit (pkgs.callPackage tofunix {}) mkOpentofuProvider mkTerraformProvider;
  address = "${registry}/${owner}/${repo}";
  base = "${mirror}/${registry}/${owner}/${repo}/";
  specs =
    pkgs.runCommand "tofunix-mirror-spec-${owner}-${repo}-${version}" {
      nativeBuildInputs = with pkgs; [curl jq cacert];
      outputHashMode = "recursive";
      outputHashAlgo = "sha256";
      outputHash = hash;
    } ''
      set -euo pipefail
      mkdir -p "$out"
      curl --fail --silent --show-error --location ${escapeShellArgs ["${base}${version}.json"]} |
        jq -ce '.archives | to_entries[] | {
          platform: .key,
          download_url: .value.url,
          shasum: (.value.hashes | map(select(startswith("zh:")) | .[3:]) | first)
        } | select(.shasum != null)' |
        while IFS= read -r spec; do
          platform=$(jq -er '.platform | select(test("^[a-z0-9]+_[a-z0-9]+$"))' <<< "$spec")
          jq 'del(.platform)' <<< "$spec" > "$out/$platform.json"
        done
    '';
  spec = fromJSON (readFile "${specs}/${GOOS}_${GOARCH}.json");
in
  if package != null
  then
    pkgs.runCommand "terraform-provider-${repo}-${version}" {
      passthru = {
        inherit version;
        provider-source-address = address;
        provider-orig-source-address = address;
      };
    } ''
      dir="$out/libexec/terraform-providers/${address}/${version}/${GOOS}_${GOARCH}"
      mkdir -p "$dir"
      install -m 0755 ${package pkgs}/bin/terraform-provider-${repo} "$dir/terraform-provider-${repo}_v${version}"
    ''
  else if mirror == null
  then mkOpentofuProvider {inherit registry owner repo version hash;}
  else
    mkTerraformProvider {
      inherit registry owner repo version;
      src = pkgs.fetchurl {
        url =
          if match "https?://.*" spec.download_url != null
          then spec.download_url
          else base + spec.download_url;
        sha256 = spec.shasum;
      };
    }
