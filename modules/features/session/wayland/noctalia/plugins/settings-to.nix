{noctalia-panel, ...}: {
  desktop = {
    binds."Mod+Ctrl+I" = {
      description = "Open noctalia configuration export menu";
      command = noctalia-panel "dmopp/settings-to-nix";
    };
  };

  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["dmopp/settings-to-nix"];
      plugin_settings."dmopp/settings-to-nix" = {
        panel_placement = "floating";
        panel_position = "center";
      };
    };
  };
}
