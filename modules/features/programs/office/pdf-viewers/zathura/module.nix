{den, ...}: {
  den.aspects.zathura = den.lib.niksos.pdfViewer.provider "zathura" {
    homeManager = {
      niksos.pdfViewer.providers.zathura = {
        launchCommand = ["zathura"];
        desktopId = "org.pwmt.zathura-pdf-mupdf.desktop";
      };

      programs.zathura = {
        enable = true;

        options = {
          font = "JetBrainsMono Nerd Font Mono 12";
          selection-notification = true;

          selection-clipboard = "clipboard";
          adjust-open = "best-fit";
          pages-per-row = "1";
          scroll-page-aware = "true";
          scroll-full-overlap = "0.01";
          scroll-step = "100";
          zoom-min = "10";
        };
      };
    };
  };
}
