{
  den.aspects.niri = {
    homeManager = {
      config,
      lib,
      pkgs,
      ...
    }: let
      inherit (builtins) attrNames intersectAttrs mapAttrs;
      inherit (lib) concatStringsSep escapeShellArg escapeShellArgs foldl' getExe;
      inherit (import ./lib.nix {inherit lib;}) mkBinds mkWorkspacesBinds mkColumnsBinds;
      inherit (config.lib.niri.actions) spawn;

      mergeBinds = foldl' (merged: bindings: let
        conflicts = attrNames (intersectAttrs merged bindings);
      in
        if conflicts == []
        then merged // bindings
        else throw "Conflicting Niri bindings: ${concatStringsSep ", " conflicts}") {};

      fish = spawn "fish" "-c";
      scratchpadAction = {
        field,
        value,
      }: command: let
        matchField =
          {
            appId = "app_id";
            title = "title";
          }.${
            field
          };
        script = pkgs.writeShellScript "niri-toggle-scratchpad" ''
          set -eu
          windows=$(niri msg --json windows)
          id=$(printf '%s\n' "$windows" | ${getExe pkgs.jaq} -r \
            --arg field ${escapeShellArg matchField} --arg value ${escapeShellArg value} \
            'first(.[] | select(.[$field] == $value) | .id) // empty')
          if [ -n "$id" ]; then
            exec niri msg action close-window --id "$id"
          fi
          exec ${escapeShellArgs command}
        '';
      in
        spawn "${script}";

      portable =
        config.niksos.desktop.resolvedBinds
        |> mapAttrs (_: {
          description,
          command,
          repeat,
          allowWhenLocked,
          cooldownMs,
          scratchpad,
        }: {
          desc = description;
          action =
            if scratchpad == null
            then spawn command
            else scratchpadAction scratchpad command;
          inherit repeat;
          allow-when-locked = allowWhenLocked;
          cooldown-ms = cooldownMs;
        });
    in {
      programs.niri.settings = with config.lib.niri.actions; {
        binds = mkBinds true (mergeBinds [
          portable
          (mkWorkspacesBinds config)
          (mkColumnsBinds 10)
          {
            "Mod+Ctrl+K" = {
              desc = "Enter the `kill mode`";
              action = fish "pkill -9 -P $(niri msg -j pick-window | jaq .pid)";
            };
            "Mod+Ctrl+Alt+Shift+E" = {
              desc = "Exit niri";
              action = quit;
            };
            "Mod+Shift+Q" = {
              desc = "Close the focused window";
              action = close-window;
            };

            "Mod+M" = {
              desc = "Toggle the maximized state of the focused column";
              action = maximize-column;
            };
            "Mod+U" = {
              desc = "Switch between preset column widths backwards";
              action = switch-preset-column-width-back;
            };
            "Mod+P" = {
              desc = "Switch between preset column widths";
              action = switch-preset-column-width;
            };

            "F11" = {
              desc = "Toggle fullscreen on the focused window";
              action = fullscreen-window;
            };
            "Mod+F" = {
              desc = "Move the focused window between the floating and the tiling layout";
              action = toggle-window-floating;
            };
            "Mod+Ctrl+F" = {
              desc = "Toggles the focus between the floating and the tiling layout";
              action = switch-focus-between-floating-and-tiling;
            };
            "Mod+Alt+F" = {
              desc = "Toggles the windowed fullscreen status for the focused window";
              action = toggle-windowed-fullscreen;
            };

            "Mod+Alt+C" = {
              desc = "Clear dynamic cast target";
              action = clear-dynamic-cast-target;
            };
            "Mod+Alt+W" = {
              desc = "Select a window for dynamic cast target";
              action = set-dynamic-cast-window;
            };
            "Mod+Alt+M" = {
              desc = "Select an output for dynamic cast target";
              action = set-dynamic-cast-monitor;
            };

            "Mod+Alt+Tab" = {
              desc = "Toggle overview";
              action = toggle-overview;
            };
          }

          {
            "Mod+Ctrl+P" = {
              desc = "Toggle airplane mode";
              action = fish "toggle_airplane_mode";
            };
          }
          {
            "Mod+K" = {
              desc = "Focus the window above";
              action = focus-window-up;
            };
            "Mod+J" = {
              desc = "Focus the window below";
              action = focus-window-down;
            };
            "Mod+H" = {
              desc = "Focus the column to the left";
              action = focus-column-left;
            };
            "Mod+L" = {
              desc = "Focus the column to the right";
              action = focus-column-right;
            };
            "Mod+Shift+K" = {
              desc = "Move the focused window up in a column";
              action = move-window-up;
            };
            "Mod+Shift+J" = {
              desc = "Move the focused window down in a column";
              action = move-window-down;
            };
            "Mod+Shift+H" = {
              desc = "Move the focused column to the left";
              action = move-column-left;
            };
            "Mod+Shift+L" = {
              desc = "Move the focused column to the right";
              action = move-column-right;
            };

            "Mod+Alt+T" = {
              desc = "Toggle the focused column between normal and tabbed display";
              action = toggle-column-tabbed-display;
            };
            "Mod+Bracketleft" = {
              desc = "Consume or expel the focused window left";
              action = consume-or-expel-window-left;
            };
            "Mod+Bracketright" = {
              desc = "Consume or expel the focused window right";
              action = consume-or-expel-window-right;
            };

            "Mod+Home" = {
              desc = "Focus the first column";
              action = focus-column-first;
            };
            "Mod+End" = {
              desc = "Focus the last column";
              action = focus-column-last;
            };
            "Mod+Shift+Home" = {
              desc = "Move the focused column to the start of the workspace";
              action = move-column-to-first;
            };
            "Mod+Shift+End" = {
              desc = "Move the focused column to the end of the workspace";
              action = move-column-to-last;
            };

            "Mod+Minus" = {
              desc = "Decrease the width of the focused window";
              action = set-window-width "-5%";
              repeat = true;
            };
            "Mod+Plus" = {
              desc = "Increase the width of the focused window";
              action = set-window-width "+5%";
              repeat = true;
            };
            "Mod+Shift+Minus" = {
              desc = "Decrease the height of the focused window";
              action = set-window-height "-5%";
              repeat = true;
            };
            "Mod+Shift+Plus" = {
              desc = "Increase the height of the focused window";
              action = set-window-height "+5%";
              repeat = true;
            };

            "Mod+WheelScrollDown" = {
              desc = "Focus the workspace below";
              action = focus-workspace-down;
              cooldown-ms = 150;
            };
            "Mod+WheelScrollUp" = {
              desc = "Focus the workspace above";
              action = focus-workspace-up;
              cooldown-ms = 150;
            };
            "Mod+Shift+WheelScrollDown" = {
              desc = "Move the focused workspace down";
              action = move-workspace-down;
              cooldown-ms = 150;
            };
            "Mod+Shift+WheelScrollUp" = {
              desc = "Move the focused workspace up";
              action = move-workspace-up;
              cooldown-ms = 150;
            };

            "Mod+Ctrl+WheelScrollDown" = {
              desc = "Focus the column to the left";
              action = focus-column-left;
              cooldown-ms = 150;
            };
            "Mod+Ctrl+WheelScrollUp" = {
              desc = "Focus the column to the right";
              action = focus-column-right;
              cooldown-ms = 150;
            };
            "Mod+Ctrl+Shift+WheelScrollDown" = {
              desc = "Move the focused column to the left";
              action = move-column-left;
              cooldown-ms = 150;
            };
            "Mod+Ctrl+Shift+WheelScrollUp" = {
              desc = "Move the focused column to the right";
              action = move-column-right;
              cooldown-ms = 150;
            };

            "Mod+Page_Down" = {
              desc = "Focus the workspace below";
              action = focus-workspace-down;
            };
            "Mod+Page_Up" = {
              desc = "Focus the workspace above";
              action = focus-workspace-up;
            };
            "Mod+Shift+Page_Down" = {
              desc = "Move the focused workspace down";
              action = move-workspace-down;
            };
            "Mod+Shift+Page_Up" = {
              desc = "Move the focused workspace up";
              action = move-workspace-up;
            };

            "Mod+Alt+K" = {
              desc = "Focus the monitor above";
              action = focus-monitor-up;
            };
            "Mod+Alt+J" = {
              desc = "Focus the monitor below";
              action = focus-monitor-down;
            };
            "Mod+Alt+H" = {
              desc = "Focus the monitor to the left";
              action = focus-monitor-left;
            };
            "Mod+Alt+L" = {
              desc = "Focus the monitor to the right";
              action = focus-monitor-right;
            };

            "Mod+Alt+Shift+K" = {
              desc = "Move the focused window to the monitor above";
              action = move-window-to-monitor-up;
            };
            "Mod+Alt+Shift+J" = {
              desc = "Move the focused window to the monitor below";
              action = move-window-to-monitor-down;
            };
            "Mod+Alt+Shift+H" = {
              desc = "Move the focused window to the monitor to the left";
              action = move-window-to-monitor-left;
            };
            "Mod+Alt+Shift+L" = {
              desc = "Move the focused window to the monitor to the right";
              action = move-window-to-monitor-right;
            };

            "Mod+Alt+Ctrl+K" = {
              desc = "Move the focused column to the monitor above";
              action = move-column-to-monitor-up;
            };
            "Mod+Alt+Ctrl+J" = {
              desc = "Move the focused column to the monitor below";
              action = move-column-to-monitor-down;
            };
            "Mod+Alt+Ctrl+H" = {
              desc = "Move the focused column to the monitor to the left";
              action = move-column-to-monitor-left;
            };
            "Mod+Alt+Ctrl+L" = {
              desc = "Move the focused column to the monitor to the right";
              action = move-column-to-monitor-right;
            };

            "Mod+Alt+Ctrl+Shift+K" = {
              desc = "Move the focused workspace to the monitor above";
              action = move-workspace-to-monitor-up;
            };
            "Mod+Alt+Ctrl+Shift+J" = {
              desc = "Move the focused workspace to the monitor below";
              action = move-workspace-to-monitor-down;
            };
            "Mod+Alt+Ctrl+Shift+H" = {
              desc = "Move the focused workspace to the monitor to the left";
              action = move-workspace-to-monitor-left;
            };
            "Mod+Alt+Ctrl+Shift+L" = {
              desc = "Move the focused workspace to the monitor to the right";
              action = move-workspace-to-monitor-right;
            };
          }
        ]);

        recent-windows.binds = with recent-windows;
          mkBinds false {
            "Mod+Tab" = {
              desc = "Switch to the next recent window";
              action = next-window;
            };
            "Mod+Shift+Tab" = {
              desc = "Switch to the previous recent window";
              action = previous-window;
            };
          };
      };
    };
  };
}
