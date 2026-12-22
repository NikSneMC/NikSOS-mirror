{
  den,
  lib,
  ...
}: let
  inherit (builtins) attrValues concatMap filter listToAttrs;
  inherit (lib) nameValuePair;
in {
  den.aspects.hosts-file.nixos.programs.ssh.knownHosts =
    concatMap attrValues (attrValues den.hosts)
    |> filter (peer: peer.hostKey != null)
    |> map (peer:
      nameValuePair peer.name {
        hostNames = [peer.name];
        publicKey = peer.hostKey;
      })
    |> listToAttrs;
}
