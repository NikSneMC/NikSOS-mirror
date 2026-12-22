{
  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [fzf nix-search-tv];

    programs.noctalia.settings.plugins.enabled = ["knyrps/nix-search"];
  };
}
