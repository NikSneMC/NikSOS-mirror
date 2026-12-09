{lib, ...}: let
  inherit (lib) genAttrs optionalAttrs unique;
in {
  den.lib.niksos.mkMimeDefaults = mimeTypes: {
    providers,
    providerOrder,
    ...
  }: let
    desktopIds = providerOrder |> map (name: providers.${name}.desktopId) |> unique;
  in
    optionalAttrs (desktopIds != []) (genAttrs mimeTypes (_: desktopIds));

  den.aspects.mimeapps = {
    homeManager = {
      xdg.configFile."mimeapps.list".force = true;
    };
  };
}
