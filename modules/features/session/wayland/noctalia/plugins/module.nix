{
  den,
  inputs,
  lib,
  ...
}: let
  inherit (builtins) mapAttrs attrValues isFunction;
  inherit (lib) filterAttrs hasPrefix removePrefix;
  inherit (den.lib.niksos) argv;
in {
  den.aspects.noctalia-plugins = let
    noctalia = argv "noctalia" "msg";
    noctalia-panel = plugin: let
      toggle = panel: noctalia "panel-toggle" "${plugin}:${panel}";
    in
      toggle "panel" // {__functor = _: toggle;};
  in {
    includes =
      inputs.import-tree
      |> (tree: tree.matchNot ".*/module\\.nix")
      |> (tree:
        tree.map (path: let
          plugin = import path;
        in
          if isFunction plugin
          then plugin {inherit argv lib noctalia noctalia-panel;}
          else plugin))
      |> (tree: tree.leaves ./.);

    homeManager = {
      programs.noctalia.settings.plugins = {
        auto_update = "none";
        enabled = [
          "icefish/phone-connect"
          "kjvdven/case-convert"
          "lepinx/typer"
          "nightwatch75/todo"
          "noctalia/kaomoji"
          "noctalia/translator"
          "whyoolw/sharednd"
          "zyrex/run-path"
        ];

        source = let
          prefix = "noctalia-plugins-";
        in
          inputs
          |> filterAttrs (name: _: hasPrefix prefix name)
          |> mapAttrs (_: toString)
          |> mapAttrs (_: removePrefix prefix)
          |> mapAttrs (name: location: {
            enabled = true;
            inherit name location;
            kind = "path";
          })
          |> attrValues;
      };
    };
  };
}
