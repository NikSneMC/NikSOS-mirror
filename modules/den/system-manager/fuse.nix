{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
in {
  options.programs.fuse.enable = mkEnableOption "use of the parent OS's FUSE device and helper";

  config = mkIf config.programs.fuse.enable {
    systemd.services.niksos-fuse = {
      description = "Check FUSE support on the parent OS";
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = [
          "/usr/bin/test -c /dev/fuse"
          "/usr/bin/test -x /usr/bin/fusermount3"
        ];
      };
    };
  };
}
