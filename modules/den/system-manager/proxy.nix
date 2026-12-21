{
  config,
  lib,
  nixosModulesPath,
  options,
  pkgs,
  ...
}: let
  upstream = import "${nixosModulesPath}/config/networking.nix" {inherit config lib options pkgs;};
in {
  options.networking = {inherit (upstream.options.networking) proxy;};
  config.networking.proxy = {inherit (upstream.config.networking.proxy) envVars;};
}
