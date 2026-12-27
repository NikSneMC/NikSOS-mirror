{den, ...}: let
  capability = den.lib.niksos.mkMimeCapability {
    name = "videoPlayer";
    baseAspect = "video-player";
    mimeTypes = [
      "video/mp4"
      "video/matroska"
      "video/vnd.avi"
      "video/webm"
    ];
  };
in {
  den = {
    lib.niksos.videoPlayer = capability;

    aspects.video-player = {
      inherit (capability) homeManager xdgApps;
    };
  };
}
