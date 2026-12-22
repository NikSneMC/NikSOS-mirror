{
  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [fzf];

    programs.noctalia.settings.plugins.enabled = ["fisherman/mathsym"];
  };
}
