{
  scope,
  hosts,
  system ? "x86_64-linux",
}: {lib, ...}: let
  inherit (builtins) mapAttrs;
  inherit (lib) filterAttrs optionalAttrs;

  static = {
    interface,
    address,
    prefixLength,
    gateway,
    nameservers,
    ipv6 ? null,
    useDHCP ? null,
    usePredictableInterfaceNames ? null,
    ...
  }: {
    nixos = {
      networking =
        {
          inherit nameservers;
          defaultGateway = {
            inherit interface;
            address = gateway;
          };
          interfaces.${interface} =
            {
              ipv4.addresses = [{inherit address prefixLength;}];
            }
            // optionalAttrs (ipv6 != null) {ipv6.addresses = [ipv6];}
            // optionalAttrs (useDHCP != null) {inherit useDHCP;};
        }
        // optionalAttrs (usePredictableInterfaceNames != null) {inherit usePredictableInterfaceNames;};
    };
  };
in {
  den = {
    hosts.${system} =
      mapAttrs (_: h: {
        addressScope = scope;
        addrs = {
          lan = h.lan.addresses or {};
          vpn = h.vpn or {};
          public = optionalAttrs (h ? uplink) {${h.uplink.interface} = h.uplink.address;};
        };
      })
      hosts;

    aspects =
      hosts
      |> filterAttrs (_: h: h ? uplink)
      |> mapAttrs (_: h: {includes = [(static h.uplink)];});
  };
}
