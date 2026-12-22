{noctalia-panel, ...}: {
  desktop = {
    binds."Mod+Ctrl+S" = {
      description = "Open QR creation tool";
      command = noctalia-panel "abuamar142/qr-share";
    };
  };

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [qrencode];

    programs.noctalia.settings.plugins.enabled = ["abuamar142/qr-share"];
  };
}
