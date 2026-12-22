{noctalia-panel, ...}: {
  desktop = {
    binds."Mod+Ctrl+P" = {
      description = "Open printer configuration";
      command = noctalia-panel "andrewdems/printers";
    };
  };

  homeManager = {
    programs.noctalia.settings = {
      plugins.enabled = ["andrewdems/printers"];
      plugin_settings."andrewdems/printers" = {
        panel_placement = "floating";
        panel_position = "center";
      };
    };
  };
}
