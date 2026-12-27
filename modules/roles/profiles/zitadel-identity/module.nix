{
  den,
  lib,
  ...
}: let
  inherit (lib) mkOption types;
  inherit (den.lib.niksos) mkCapability secretRef;
  nullable = type:
    mkOption {
      type = types.nullOr type;
      default = null;
    };
in {
  den.lib.niksos.zitadelIdentity = mkCapability {
    name = "zitadel-identity";
    options = {
      domain = mkOption {type = types.strMatching "[a-zA-Z0-9.-]+";};
      listenPort = mkOption {
        type = types.port;
        default = 8443;
      };
      masterKey = nullable secretRef;
      certificateDirectory = nullable types.path;
      adminEnvironmentFile = nullable types.path;
      initialAdmin = nullable types.attrs;
    };
    aspect = import ./role.nix {inherit den lib;};
  };
}
