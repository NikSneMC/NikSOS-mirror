{
  config,
  lib,
  nixosModulesPath,
  pkgs,
  utils,
  ...
}: let
  inherit (builtins) toString;
  inherit (lib) getLib getExe mkIf optionalString mapAttrsToList;
  upstream = import "${nixosModulesPath}/services/display-managers/greetd.nix" {inherit config lib pkgs utils;};
  cfg = config.services.greetd;
  dm = config.services.displayManager;
  account = "niksos-greeter";
  greeterUser = pkgs.writeText "${account}.conf" ''
    u ${account} - "NikSOS graphical login" /run/${account}
  '';
  format = pkgs.formats.toml {};
  settings = format.generate "niksos-greetd.toml" cfg.settings;
  startGreetd = pkgs.writeShellScript "niksos-greetd" ''
    export LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libpam.so.0:/usr/lib/x86_64-linux-gnu/libpam_misc.so.0
    export LD_LIBRARY_PATH=${getLib pkgs.glibc}/lib:/usr/lib/x86_64-linux-gnu
    exec ${getExe cfg.package} --config ${settings}
  '';
  pam = ''
    @include common-auth
    @include common-account
    @include common-session
    @include common-password
  '';
in {
  imports = [./pam.nix] ++ upstream.imports;
  inherit (upstream) options;

  config = mkIf cfg.enable {
    services.displayManager.enable = true;
    services.greetd.settings = {
      terminal = {
        vt = 1;
        switch = true;
      };
      general = {
        service = "niksos-greetd";
        runfile = "/run/niksos-greetd.run";
      };
      default_session = {
        user = account;
        service = "niksos-greetd-greeter";
      };
    };
    users.users.${account} = {
      enable = false;
      isSystemUser = true;
      group = account;
      home = "/run/${account}";
    };
    users.groups.${account} = {};
    assertions = [
      {
        assertion = dm.sessionData.sessionNames != [];
        message = "greetd requires a configured desktop session.";
      }
      {
        assertion = (cfg.settings.default_session.command or "") != "";
        message = "greetd requires an explicit default session command.";
      }
    ];
    security.pam.services = {
      niksos-greetd.text =
        pam
        + optionalString (config.security.pam.loginLimits != []) ''
          session optional pam_limits.so conf=/etc/niksos/security/limits.conf
        '';
      niksos-greetd-greeter.text = pam;
    };
    systemd.services.niksos-greetd = {
      description = "NikSOS graphical login";
      wantedBy = ["multi-user.target"];
      wants = ["systemd-user-sessions.service"];
      after =
        ["systemd-user-sessions.service" "getty@tty1.service"]
        ++ mapAttrsToList (_: {home, ...}: "home-manager-${utils.escapeSystemdPath home.username}.service") config.home-manager.users;
      conflicts = ["getty@tty1.service"];
      unitConfig.ConditionPathExists = "!/etc/systemd/system/display-manager.service";
      serviceConfig =
        upstream.config.content.systemd.services.greetd.serviceConfig
        // {
          ExecStartPre = [
            "/usr/bin/systemd-sysusers ${greeterUser}"
            "/usr/bin/install -d -m 0700 -o ${account} /run/${account}"
          ];
          ExecStart = toString startGreetd;
        };
    };
  };
}
