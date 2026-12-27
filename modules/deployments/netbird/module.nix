{lib, ...}: {
  den.lib.niksos = {
    netbirdPeers = import ./peers.nix {inherit lib;};
  };
}
