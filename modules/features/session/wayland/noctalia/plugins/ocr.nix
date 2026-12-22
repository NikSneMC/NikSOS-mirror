{
  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [grim slurp tesseract];

    programs.noctalia.settings.plugins.enabled = ["fel/ocr"];
  };
}
