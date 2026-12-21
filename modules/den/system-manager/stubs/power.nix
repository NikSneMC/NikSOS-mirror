{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption;
in {
  options.services = {
    tlp.enable = mkEnableOption "TLP (not managed by this profile)";
    auto-cpufreq.enable = mkEnableOption "auto-cpufreq (not managed by this profile)";
  };

  config.assertions = [
    {
      assertion = !(config.services.tlp.enable || config.services.auto-cpufreq.enable);
      message = "This System Manager profile only manages power-profiles-daemon.";
    }
  ];
}
