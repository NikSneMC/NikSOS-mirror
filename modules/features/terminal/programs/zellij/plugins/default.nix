{import-tree}: {lib, ...} @ args: let
  inherit (builtins) concatStringsSep fetchurl filter;
  inherit (lib) fakeHash;

  mkZellijPlugin = {
    url,
    name,
    sha256 ? fakeHash,
    load ? false,
    permissions ? null,
    config ? "",
  }: let
    package = fetchurl {
      inherit url sha256;
      name = "zellij-plugin-${name}";
    };
  in {
    inherit name load permissions package;

    config =
      # kdl
      ''
        ${name} location="file://${package}" {
          ${config}
        }
      '';
  };

  joinLines = concatStringsSep "\n";

  plugins =
    (import-tree.matchNot ".*/default\\.nix").leaves ./.
    |> map (
      file:
        import file args
        |> mkZellijPlugin
    );

  configs =
    plugins
    |> map (plugin: plugin.config)
    |> joinLines;

  toLoad =
    plugins
    |> filter (plugin: plugin.load)
    |> map (plugin: plugin.name)
    |> joinLines;
in {
  # kdl
  config = ''
    plugins {
      ${configs}
    }

    load_plugins {
      ${toLoad}
    }
  '';
  permissions =
    plugins
    |> filter ({permissions, ...}: permissions != null)
    |> map (
      {
        package,
        permissions,
        ...
      }:
        # kdl
        ''
          "${package}" {
            ${joinLines permissions}
          }
        ''
    )
    |> joinLines;
}
