{
  den.aspects.libreoffice = {
    homeManager = {pkgs, ...}: {
      programs.libreoffice = {
        enable = true;
        package = pkgs.libreoffice-qt.override {
          extraMakeWrapperArgs = [
            "--set OOO_FORCE_DESKTOP plasma6"
          ];
        };

        settings = {
          "/org.openoffice.Office.Common/Misc" = {
            SymbolStyle = "sifr_dark";
          };
        };
      };
    };
  };
}
