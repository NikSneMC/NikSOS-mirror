{
  den.aspects.xdg-user-dirs = {
    homeManager = {
      config,
      pkgs,
      ...
    }: let
      inherit (builtins) listToAttrs mapAttrs;

      imageViewer = ["org.gnome.Loupe"];
      videoPlayer = ["io.github.celluloid_player.Celluloid"];
      audioPlayer = ["io.bassi.Amberol"];

      xdgAssociations = type: program: list:
        list
        |> map (e: {
          name = "${type}/${e}";
          value = program;
        })
        |> listToAttrs;

      image = xdgAssociations "image" imageViewer ["png" "svg" "jpeg" "gif"];
      video = xdgAssociations "video" videoPlayer ["mp4" "avi" "mkv"];
      audio = xdgAssociations "audio" audioPlayer ["mp3" "flac" "wav" "aac"];
      associations = mapAttrs (_: v: (map (e: "${e}.desktop") v)) ({
          "application/pdf" = ["org.pwmt.zathura-pdf-mupdf"];
        }
        // image
        // video
        // audio);
    in {
      xdg = {
        enable = true;
        cacheHome = config.home.homeDirectory + "/.local/cache";

        mimeApps = {
          enable = true;
          defaultApplications = associations;
        };

        userDirs = {
          enable = true;
          createDirectories = true;
          setSessionVariables = true;
          extraConfig = {
            SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
          };
        };
      };

      home.packages = [pkgs.xdg-utils];
    };
  };
}
