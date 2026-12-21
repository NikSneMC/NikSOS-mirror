{
  config,
  lib,
  nixosModulesPath,
  pkgs,
  ...
}: let
  inherit (builtins) removeAttrs;
  upstream = import "${nixosModulesPath}/config/i18n.nix" {inherit config lib pkgs;};
  sessionVariables =
    upstream.config.environment.sessionVariables
    // {
      LOCALE_ARCHIVE = "${config.i18n.glibcLocales}/lib/locale/locale-archive";
    };
in {
  options.i18n = removeAttrs upstream.options.i18n ["glibcLocales"];

  config = {
    inherit (upstream.config) warnings;
    assertions = [
      {
        assertion = !config.i18n.imperativeLocale;
        message = "System Manager does not manage the parent OS's locale.conf.";
      }
    ];
    home-manager.sharedModules = [
      {
        home = {inherit sessionVariables;};
        systemd.user = {inherit sessionVariables;};
      }
    ];
  };
}
