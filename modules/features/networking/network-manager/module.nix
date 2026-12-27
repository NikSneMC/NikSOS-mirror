{
  den.aspects.network-manager = {
    nixos = {
      networking.networkmanager = {
        enable = true;
        dns = "systemd-resolved";
      };

      services.resolved.enable = true;
    };

    provides = {
      no-wait-online = {
        nixos = {
          systemd.services.NetworkManager-wait-online.enable = false;
        };
      };
    };
  };
}
