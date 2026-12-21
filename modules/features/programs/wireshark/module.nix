{
  inputs,
  lib,
  ...
}: let
  inherit (lib) mkDefault;
in {
  den.aspects.wireshark = {
    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/wireshark.nix"];
      programs.wireshark.dumpcap.enable = mkDefault false;
    };

    os = {
      programs.wireshark.enable = true;
    };
  };
}
