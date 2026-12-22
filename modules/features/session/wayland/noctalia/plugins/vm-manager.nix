{noctalia-panel, ...}: {
  desktop = {
    binds."Mod+Shift+V" = {
      description = "Open VM management menu";
      command = noctalia-panel "tiobaka/vm-manager" "manager";
    };
  };

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [virt-viewer];

    programs.noctalia.settings = {
      plugins.enabled = ["tiobaka/vm-manager"];
      plugin_settings."tiobaka/vm-manager" = {
        manager_placement = "floating";
        manager_position = "center";
      };
    };
  };
}
