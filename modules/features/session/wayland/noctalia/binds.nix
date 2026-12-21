{argv}: {
  "Mod+Ctrl+Alt+S" = {
    description = "Reload noctalia";
    command = argv "noctalia" "msg" "config-reload";
  };
  "Mod+A" = {
    description = "Launch app menu";
    command = argv "noctalia" "msg" "panel-toggle" "launcher";
  };
  "Mod+I" = {
    description = "Open noctalia settings";
    command = argv "noctalia" "msg" "settings-toggle";
  };
  "Mod+N" = {
    description = "Open notification center";
    command = argv "noctalia" "msg" "panel-toggle" "control-center" "notifications";
  };
  "Mod+R" = {
    description = "Execute command";
    command = argv "noctalia" "msg" "panel-toggle" "launcher" "/r ";
  };
  "Mod+V" = {
    description = "Open clipboard history";
    command = argv "noctalia" "msg" "panel-toggle" "clipboard";
  };
  "Mod+Escape" = {
    description = "Open logout menu";
    command = argv "noctalia" "msg" "panel-toggle" "session";
  };
  "Mod+Semicolon" = {
    description = "Open emoju menu";
    command = argv "noctalia" "msg" "panel-toggle" "launcher" "/emo ";
  };
  "Mod+Shift+G" = {
    description = "Lock session";
    command = argv "noctalia" "msg" "session" "lock";
  };
  "Mod+Shift+N" = {
    description = "Mute notifications";
    command = argv "noctalia" "msg" "notification-dnd-toggle";
  };
  "Mod+Shift+X" = {
    description = "Clear clipboard";
    command = argv "noctalia" "msg" "clipboard-clear";
  };
  "Mod+Shift+S" = {
    description = "Take a screenshot";
    command = argv "noctalia" "msg" "screenshot-region";
  };
  "Mod+Shift+Alt+S" = {
    description = "Take a screenshot (screen)";
    command = argv "noctalia" "msg" "screenshot-fullscreen";
  };
  "Mod+Shift+Ctrl+Alt+S" = {
    description = "Take a screenshot (all screens)";
    command = argv "noctalia" "msg" "screenshot-fullscreen" "all";
  };
  "Mod+Ctrl+B" = {
    description = "Toggle bluetooth";
    command = argv "noctalia" "msg" "bluetooth-toggle";
  };
  "Mod+Ctrl+N" = {
    description = "Toggle night mode";
    command = argv "noctalia" "msg" "nightlight-force-toggle";
  };
  "Mod+Ctrl+W" = {
    description = "Toggle wi-fi";
    command = argv "noctalia" "msg" "wifi-toggle";
  };
  "XF86MonBrightnessUp" = {
    description = "Increase brightness";
    command = argv "noctalia" "msg" "brightness-up";
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86MonBrightnessDown" = {
    description = "Decrease brightness";
    command = argv "noctalia" "msg" "brightness-down";
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86AudioRaiseVolume" = {
    description = "Increase volume";
    command = argv "noctalia" "msg" "volume-up";
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86AudioLowerVolume" = {
    description = "Decrease volume";
    command = argv "noctalia" "msg" "volume-down";
    allowWhenLocked = true;
    repeat = true;
  };
  "Ctrl+XF86AudioRaiseVolume" = {
    description = "Increase volume by 1%";
    command = argv "noctalia" "msg" "volume-up" "1";
    allowWhenLocked = true;
    repeat = true;
  };
  "Ctrl+XF86AudioLowerVolume" = {
    description = "Decrease volume by 1%";
    command = argv "noctalia" "msg" "volume-down" "1";
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86AudioMute" = {
    description = "Mute audio";
    command = argv "noctalia" "msg" "volume-mute";
    allowWhenLocked = true;
  };
  "XF86AudioMicMute" = {
    description = "Mute microphone";
    command = argv "noctalia" "msg" "mic-mute";
    allowWhenLocked = true;
  };
  "XF86AudioPlay" = {
    description = "Toggle media play/pause";
    command = argv "noctalia" "msg" "media" "toggle";
    allowWhenLocked = true;
  };
  "XF86AudioPrev" = {
    description = "Move to the previous track";
    command = argv "noctalia" "msg" "media" "previous";
    allowWhenLocked = true;
  };
  "XF86AudioNext" = {
    description = "Move to the next track";
    command = argv "noctalia" "msg" "media" "next";
    allowWhenLocked = true;
  };
  "Mod+Ctrl+D" = {
    description = "Power off all monitors via DPMS";
    command = argv "noctalia" "msg" "dpms-off";
    allowWhenLocked = true;
  };
}
