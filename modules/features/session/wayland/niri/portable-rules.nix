{
  config,
  lib,
  ...
}: let
  inherit (builtins) attrValues;
  inherit (lib) escapeRegex filterAttrs mkAfter optionalAttrs;
  window = config.niksos.desktop.window_rules;
  layer = config.niksos.desktop.layer_rules;
  matchesFor = rule: let
    inherit (rule) matches capability;
    providers = config.niksos.${capability.name};
    selected =
      if capability == null
      then []
      else if capability.scope == "primary"
      then [providers.primary]
      else attrValues providers.providers;
  in
    map (match:
      filterAttrs (_: value: value != null) {
        app-id = match.appId;
        inherit (match) title;
      })
    matches
    ++ map ({appId, ...}: {app-id = "(?i)^${escapeRegex appId}$";}) selected;
in {
  assertions =
    map (rule: {
      assertion = (rule.capability != null || rule.matches != []) && builtins.all (match: match.appId != null || match.title != null) rule.matches;
      message = "A portable Niri window rule must match an app ID, title, or program capability.";
    })
    window;

  programs.niri.settings = {
    window-rules = mkAfter (window
      |> map (rule:
        {
          matches = matchesFor rule;
        }
        // optionalAttrs (rule.workspace != null) {
          open-on-workspace = config.programs.niri.settings.workspaces.${toString rule.workspace}.name;
        }
        // optionalAttrs rule.floating {open-floating = true;}
        // optionalAttrs rule.fullscreen {open-fullscreen = true;}
        // optionalAttrs rule.maximized {open-maximized = true;}
        // optionalAttrs rule.blur {background-effect.blur = true;}
        // optionalAttrs rule.private {
          block-out-from = {
            target = "screen-capture";
            kind = "hide";
          };
        })
      |> builtins.filter (rule: rule.matches != []));

    layer-rules = mkAfter (map (rule:
        {
          matches = map (namespace: {inherit namespace;}) rule.namespaces;
        }
        // optionalAttrs rule.backdrop {place-within-backdrop = true;}
        // optionalAttrs rule.private {
          block-out-from = {
            target = "screen-capture";
            kind = "hide";
          };
        })
      layer);
  };
}
