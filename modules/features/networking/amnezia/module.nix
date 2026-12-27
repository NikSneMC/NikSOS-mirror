{
  den,
  inputs,
  ...
}: let
  inherit (den.lib.niksos) argv mkScratchpadBind;
in {
  den.aspects.amnezia = {
    provides.scratchpad = {
      includes = with den.aspects; [amnezia];

      desktop = {
        window_rules = [
          {
            matches = [{title = "AmneziaVPN";}];
            floating = true;
            private = true;
          }
        ];
        binds = {
          "Mod+Ctrl+A" =
            mkScratchpadBind {
              field = "title";
              value = "AmneziaVPN";
            } {
              description = "Toggle anti RKN software";
              command = argv "AmneziaVPN";
            };
        };
      };
    };

    systemManager = {
      imports = ["${inputs.system-manager.inputs.nixpkgs}/nixos/modules/programs/amnezia-vpn.nix"];
      systemd.services.AmneziaVPN = {
        after = ["niksos-resolved.service"];
        requires = ["niksos-resolved.service"];
      };
    };

    os = {
      config,
      lib,
      options,
      pkgs,
      ...
    }: let
      inherit (lib) optionalAttrs;
    in {
      boot = optionalAttrs (options ? boot.extraModulePackages) {
        # FIXME: https://github.com/amnezia-vpn/amneziawg-linux-kernel-module/issues/138
        extraModulePackages = with config.boot.kernelPackages; [amneziawg];
      };

      environment.systemPackages = with pkgs; [amneziawg-tools];

      programs.amnezia-vpn.enable = true;
    };
  };
}
