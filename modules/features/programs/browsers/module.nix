{
  den,
  lib,
  ...
}: let
  inherit (lib) head mkOption optionalAttrs;
  inherit (lib.types) nonEmptyStr;
  inherit (den.lib.niksos) mkProgramCapability;
  mimeTypes = [
    "application/json"
    "application/x-extension-htm"
    "application/x-extension-html"
    "application/x-extension-shtml"
    "application/x-extension-xht"
    "application/x-extension-xhtml"
    "application/xhtml+xml"
    "text/html"
    "x-scheme-handler/about"
    "x-scheme-handler/chrome"
    "x-scheme-handler/ftp"
    "x-scheme-handler/http"
    "x-scheme-handler/https"
    "x-scheme-handler/unknown"
  ];
in {
  den = {
    lib.niksos.browser = mkProgramCapability {
      name = "browser";
      baseAspect = "browser";
      roles = ["primary" "secondary"];
      metadata = {
        desktopId = mkOption {
          type = nonEmptyStr;
          description = "Desktop entry ID for web links, including the .desktop suffix.";
        };
        appId = mkOption {
          type = nonEmptyStr;
          description = "Wayland application ID of browser windows.";
        };
      };
    };

    aspects.browser = {
      desktop = {
        window_rules = [
          {
            capability = {
              name = "browser";
              scope = "primary";
            };
            workspace = 2;
          }
        ];

        binds = {
          "Mod+B" = {
            description = "Launch primary browser";
            command.capability = "browser";
          };
          "Mod+Shift+B" = {
            description = "Launch secondary browser";
            command.capability = "browser";
            command.role = "secondary";
            optional = true;
          };
        };
      };

      xdgApps = {
        capabilities.browser = mimeTypes;
      };

      homeManager = {config, ...}: let
        inherit (config.niksos) browser;
        inherit (browser) providers providerOrder;
      in {
        options = den.lib.niksos.browser.options config;

        config = {
          home.sessionVariables = optionalAttrs (providerOrder != []) {
            BROWSER = providers.${head providerOrder}.escapedLaunchCommand;
          };
        };
      };
    };
  };
}
