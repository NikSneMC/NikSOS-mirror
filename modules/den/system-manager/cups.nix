{
  config,
  lib,
  nixosModulesPath,
  pkgs,
  ...
}: let
  inherit (builtins) length head elemAt;
  inherit (lib) recursiveUpdate replaceStrings splitString mkMerge mkIf mkForce;
  cupsConfig = recursiveUpdate config {security.polkit.enable = false;};
  upstream = import "${nixosModulesPath}/services/printing/cupsd.nix" {
    inherit lib;
    pkgs =
      pkgs
      // {
        writeTextFile = file:
          pkgs.writeTextFile (
            if (file.destination or "") == "/etc/cups/cups-files.conf"
            then file // {text = replaceStrings ["SystemGroup root wheel lpadmin"] ["SystemGroup root lpadmin"] file.text;}
            else file
          );
      };
    config = cupsConfig;
  };
  service = upstream.config.content.systemd.services.cups;
  cups = head service.path;
  state = "/var/lib/cups";
  marker = "# First, clean existing symlinks";
  start = splitString "# Backwards compatibility" service.preStart;
  end = splitString marker (elemAt start 1);
  preStart =
    if length start == 2 && length end == 2
    then head start + marker + elemAt end 1
    else throw "Upstream CUPS startup changed; review its /etc/cups migration before enabling it on System Manager.";
in
  upstream
  // {
    config = mkMerge [
      upstream.config
      (mkIf config.services.printing.enable {
        environment.etc.cups.enable = false;
        services.printing.extraFilesConf = "ServerRoot ${state}";
        systemd.services.cups = {
          preStart = mkForce preStart;
          serviceConfig.ExecStart = [
            ""
            "${cups}/sbin/cupsd -l -c ${state}/cupsd.conf -s ${state}/cups-files.conf"
          ];
        };
      })
    ];
  }
