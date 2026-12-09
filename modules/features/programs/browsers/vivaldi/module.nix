{den, ...}: {
  den.aspects.vivaldi = den.lib.niksos.browser.provider "vivaldi" {
    homeManager = {pkgs, ...}: {
      niksos.browser.providers.vivaldi = {
        launchCommand = ["vivaldi"];
        desktopId = "vivaldi-stable.desktop";
        appId = "vivaldi-stable";
      };

      programs.vivaldi = {
        enable = true;
        package = pkgs.vivaldi.override {
          proprietaryCodecs = true;
          enableWidevine = true;
        };
        commandLineArgs = [
          "--enable-features=UseOzonePlatform"
          "--ozone-platform=wayland"
        ];
        extensions = [
          "cjpalhdlnbpafiamejdnhcphjbkeiagm"
          "kjhdffcfinhkdfbbhjlfoadcdfgihmlp"
          "eimadpbcbfnmbkopoojfekhnkhdbieeh"
          "apmmpaebfobifelkijhaljbmpcgbjbdo"
          "cbghhgpcnddeihccjmnadmkaejncjndb"
          "mnjggcdmjocbbbhaepdhchncahnbgone"
          "pljikjgdcelenhecaainhheabilopmcc"
        ];
      };

      home.packages = with pkgs; [
        vivaldi-ffmpeg-codecs
      ];
    };
  };
}
