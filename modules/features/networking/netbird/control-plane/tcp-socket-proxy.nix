{listeners}: {
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mapAttrs optional optionalAttrs;
in {
  systemd = {
    sockets =
      listeners
      |> mapAttrs (_: listener: {
        wantedBy = ["multi-user.target"];
        requires = optional (listener ? listenUnit) listener.listenUnit;
        after = optional (listener ? listenUnit) listener.listenUnit;
        before = ["shutdown.target"];
        conflicts = ["shutdown.target"];
        unitConfig.DefaultDependencies = false;
        listenStreams = [listener.listen];
        socketConfig = optionalAttrs (listener ? listenInterface) {
          BindToDevice = listener.listenInterface;
        };
      });

    services =
      listeners
      |> mapAttrs (_: listener: {
        requires = optional (listener ? upstreamUnit) listener.upstreamUnit;
        after = optional (listener ? upstreamUnit) listener.upstreamUnit;
        serviceConfig = {
          DynamicUser = true;
          ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd ${listener.target}";
        };
      });
  };
}
