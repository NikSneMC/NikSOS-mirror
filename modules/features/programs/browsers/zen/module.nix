{
  den,
  inputs,
  lib,
  ...
}: let
  inherit (lib) genAttrs;

  launchCommand = ["zen-beta"];
  desktopId = "zen-beta.desktop";
  mimeAdapter = purpose: capability: mimeTypes:
    den.lib.niksos.${capability}.providerAt ["zen" purpose] "zen" {
      includes = with den.aspects; [zen];

      xdgApps = {
        addedAssociations = genAttrs mimeTypes (_: [desktopId]);
      };

      homeManager = {
        niksos.${capability}.providers.zen = {inherit launchCommand desktopId mimeTypes;};
      };
    };
in {
  flake-file.inputs = {
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };

  den.aspects.zen = den.lib.niksos.browser.provider "zen" {
    provides = {
      audio = mimeAdapter "audio" "audioPlayer" ["audio/flac" "audio/mpeg" "audio/vnd.wave"];
      image = mimeAdapter "image" "imageViewer" ["image/gif" "image/jpeg" "image/png" "image/svg+xml"];
      pdf = mimeAdapter "pdf" "pdfViewer" ["application/pdf"];
      video = mimeAdapter "video" "videoPlayer" ["video/mp4" "video/webm"];
    };

    homeManager = {
      assets,
      config,
      pkgs,
      ...
    }: {
      imports = [inputs.zen-browser.homeModules.beta];

      niksos.browser.providers.zen = {
        inherit launchCommand desktopId;
        appId = "zen-beta";
      };

      programs.zen-browser = let
        languagePacks = [
          "en-US"
          "en-GB"
          "ru"
          "ja"
        ];
      in {
        enable = true;

        icon = "${assets}/icons/zen-browser/icon.svg";

        inherit languagePacks;

        nativeMessagingHosts = with pkgs; [
          firefoxpwa
        ];

        policies = let
          DownloadDirectory = "${config.home.homeDirectory}/Downloads/Zen Browser";
        in {
          AIControls = {
            Default = {
              Value = "blocked";
              Locked = true;
            };
            Translations.Value = "available";
            PDFAltText.Value = "available";
          };
          AppAutoUpdate = false;
          DefaultDownloadDirectory = DownloadDirectory;
          DisableAppUpdate = true;
          DisableFeedbackCommands = true;
          DisableFirefoxStudies = true;
          DisablePocket = true;
          DisableSetDesktopBackground = true;
          DisableTelemetry = true;
          DontCheckDefaultBrowser = true;
          inherit DownloadDirectory;
          EnableTrackingProtection = {
            Value = true;
            Locked = true;
            Cryptomining = true;
            Fingerprinting = true;
            EmailTracking = true;
            SuspectedFingerprinting = true;
          };
          GenerativeAI = {
            Enabled = false;
            Locked = true;
          };
          NoDefaultBookmarks = true;
          RequestedLocales = languagePacks;
          SkipTermsOfUse = true;
          StartDownloadsInTempDirectory = true;
          TranslateEnabled = true;
          UserMessaging = {
            ExtensionRecommendations = false;
            FeatureRecommendations = false;
            UrlbarInterventions = false;
            SkipOnboarding = true;
            MoreFromMozilla = false;
            FirefoxLabs = false;
            Locked = true;
          };
        };
      };
    };
  };
}
