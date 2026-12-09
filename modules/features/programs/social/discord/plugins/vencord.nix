{
  imports = [./sortFriendRequests.nix];

  programs.nixcord.config.plugins.spotifyControls.enable = true;
}
