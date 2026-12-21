{inputs, ...}: {
  den.aspects.pipewire = {
    systemManager = {
      imports = with inputs.system-manager.inputs; [
        "${nixpkgs}/nixos/modules/services/desktops/pipewire/pipewire.nix"
        "${nixpkgs}/nixos/modules/services/desktops/pipewire/wireplumber.nix"
      ];
    };

    os = {
      lib,
      pkgs,
      ...
    }: let
      inherit (lib) mkForce;
    in {
      services = {
        pipewire = {
          enable = true;
          alsa = {
            enable = true;
            support32Bit = true;
          };
          pulse.enable = true;

          extraLadspaPackages = [pkgs.deepfilternet];
          extraConfig.pipewire."99-input-denoising" = {
            "context.properties" = {
              "link.max-buffers" = 16;
              "core.daemon" = true;
              "core.name" = "pipewire-0";
              "module.x11.bell" = false;
              "module.access" = true;
              "module.jackdbus-detect" = false;
            };

            "context.modules" = [
              {
                name = "libpipewire-module-filter-chain";
                args = {
                  "node.description" = "DeepFilter Noise Canceling source";
                  "media.name" = "DeepFilter Noise Canceling source";

                  "filter.graph" = {
                    nodes = [
                      {
                        type = "ladspa";
                        name = "DeepFilter Mono";
                        plugin = "libdeep_filter_ladspa";
                        label = "deep_filter_mono";
                        control = {
                          "Attenuation Limit (dB)" = 100;
                        };
                      }
                    ];
                  };

                  "audio.rate" = 48000;
                  "audio.position" = "[MONO]";

                  "capture.props"."node.passive" = true;
                  "playback.props"."media.class" = "Audio/Source";
                };
              }
            ];
          };
        };

        pulseaudio.enable = mkForce false;
      };
    };
  };
}
