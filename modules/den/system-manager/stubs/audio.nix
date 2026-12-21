{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption;
  inherit (config.services) pulseaudio jack;
  inherit (config.hardware.bluetooth) hsphfpd;
in {
  options = {
    services.pulseaudio = {
      enable = mkEnableOption "a standalone PulseAudio daemon (not managed here)";
      support32Bit = mkEnableOption "32-bit support for standalone PulseAudio (not managed here)";
    };
    services.jack.jackd.enable = mkEnableOption "a standalone JACK daemon (not managed here)";
    hardware.bluetooth.hsphfpd.enable = mkEnableOption "the standalone headset profile daemon (not managed here)";
  };

  config.assertions = [
    {
      assertion = !(pulseaudio.enable || pulseaudio.support32Bit || jack.jackd.enable || hsphfpd.enable);
      message = "System Manager manages PipeWire, not standalone PulseAudio, JACK, or hsphfpd.";
    }
  ];
}
