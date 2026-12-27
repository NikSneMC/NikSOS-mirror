{den, ...}: let
  capability = den.lib.niksos.mkMimeCapability {
    name = "audioPlayer";
    baseAspect = "audio-player";
    mimeTypes = [
      "audio/aac"
      "audio/flac"
      "audio/mpeg"
      "audio/vnd.wave"
    ];
  };
in {
  den = {
    lib.niksos.audioPlayer = capability;

    aspects.audio-player = {
      inherit (capability) homeManager xdgApps;
    };
  };
}
