{
  autoPatchelfHook,
  fetchurl,
  lib,
  stdenvNoCC,
}: let
  version = "4.23.2";
  releases = {
    x86_64-linux = {
      arch = "amd64";
      sha256 = "ef8845f856a2b02d934db0c9a48586db9a600dab71d2f620e4aa145a5a8a577b";
    };
    aarch64-linux = {
      arch = "arm64";
      sha256 = "d11fe800d549ac5186807969f4262b186ed97b908a96c7a7fb036c9588adccd6";
    };
  };
  inherit (releases.${stdenvNoCC.hostPlatform.system}) arch sha256;
in
  stdenvNoCC.mkDerivation {
    pname = "zitadel";
    inherit version;
    src = fetchurl {
      url = "https://github.com/zitadel/zitadel/releases/download/v${version}/zitadel-linux-${arch}.tar.gz";
      inherit sha256;
    };
    nativeBuildInputs = [autoPatchelfHook];
    installPhase = ''
      runHook preInstall
      install -Dm755 zitadel "$out/bin/zitadel"
      runHook postInstall
    '';
    meta = {
      description = "Identity and access management platform";
      homepage = "https://zitadel.com";
      license = lib.licenses.agpl3Only;
      mainProgram = "zitadel";
      platforms = builtins.attrNames releases;
    };
  }
