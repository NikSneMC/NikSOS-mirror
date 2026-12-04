{
  programs.nixcord.config.plugins.musicControls = {
    enable = true;
    hoverControls = false;
    lyricDelay = 0.0;
    lyricsConversion = "None";
    lyricsPosition = "below";
    previousButtonRestartsTrack = true;
    showFailedToasts = true;
    showMusicNoteOnNoLyrics = true;
    showSpotifyControls = true;
    showSpotifyLyrics = true;
    showTidalControls = true;
    showTidalLyrics = true;
    translateTo = "en";
    useSpotifyUris = true;
    websocketUrl = "ws://localhost:24123";
  };
}
