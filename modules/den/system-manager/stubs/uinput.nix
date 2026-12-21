{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkOverride;
in {
  options.hardware.uinput.enable = mkEnableOption "managed uinput access (provided only by the parent OS)";

  config = {
    hardware.uinput.enable = mkOverride 900 false;
    assertions = [
      {
        assertion = !config.hardware.uinput.enable;
        message = "System Manager does not grant access to the parent OS's uinput device.";
      }
    ];
  };
}
