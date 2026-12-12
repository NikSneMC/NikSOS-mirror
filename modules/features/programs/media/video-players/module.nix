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
  den.lib.niksos.videoPlayer = capability;
  den.aspects.video-player = {
    inherit (capability) homeManager xdgApps;
  };
}
