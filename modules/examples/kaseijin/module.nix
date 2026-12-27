{den, ...}: {
  den = {
    hosts.x86_64-linux.kaseijin = {
      class = "systemManager";
      home-manager.module = den.lib.niksos.systemManagerHomeModule;
      users.ubuntu.aspect = den.aspects.kaseijin-desktop;
    };

    aspects.kaseijin = {
      systemManager = {inputs', ...}: {
        services.greetd.settings.initial_session = {
          user = "ubuntu";
          command = "${inputs'.niri.packages.niri-unstable}/bin/niri-session";
          service = "niksos-greetd";
        };
      };
    };
  };
}
