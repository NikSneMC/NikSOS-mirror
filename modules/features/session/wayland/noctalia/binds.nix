{
  "Mod+Ctrl+Alt+S" = {
    description = "Reload noctalia";
    command = ["noctalia" "msg" "config-reload"];
  };
  "Mod+A" = {
    description = "Launch app menu";
    command = ["noctalia" "msg" "panel-toggle" "launcher"];
  };
  "Mod+I" = {
    description = "Open noctalia settings";
    command = ["noctalia" "msg" "settings-toggle"];
  };
  "Mod+N" = {
    description = "Open notification center";
    command = ["noctalia" "msg" "panel-toggle" "control-center" "notifications"];
  };
  "Mod+R" = {
    description = "Execute command";
    command = ["noctalia" "msg" "panel-toggle" "launcher" "/r "];
  };
  "Mod+V" = {
    description = "Open clipboard history";
    command = ["noctalia" "msg" "panel-toggle" "clipboard"];
  };
  "Mod+Escape" = {
    description = "Open logout menu";
    command = ["noctalia" "msg" "panel-toggle" "session"];
  };
  "Mod+Semicolon" = {
    description = "Open emoju menu";
    command = ["noctalia" "msg" "panel-toggle" "launcher" "/emo "];
  };
  "Mod+Shift+G" = {
    description = "Lock session";
    command = ["noctalia" "msg" "session" "lock"];
  };
  "Mod+Shift+N" = {
    description = "Mute notifications";
    command = ["noctalia" "msg" "notification-dnd-toggle"];
  };
  "Mod+Shift+X" = {
    description = "Clear clipboard";
    command = ["noctalia" "msg" "clipboard-clear"];
  };
  "Mod+Shift+S" = {
    description = "Take a screenshot";
    command = ["noctalia" "msg" "screenshot-region"];
  };
  "Mod+Shift+Alt+S" = {
    description = "Take a screenshot (screen)";
    command = ["noctalia" "msg" "screenshot-fullscreen"];
  };
  "Mod+Shift+Ctrl+Alt+S" = {
    description = "Take a screenshot (all screens)";
    command = ["noctalia" "msg" "screenshot-fullscreen" "all"];
  };
  "Mod+Ctrl+B" = {
    description = "Toggle bluetooth";
    command = ["noctalia" "msg" "bluetooth-toggle"];
  };
  "Mod+Ctrl+N" = {
    description = "Toggle night mode";
    command = ["noctalia" "msg" "nightlight-force-toggle"];
  };
  "Mod+Ctrl+W" = {
    description = "Toggle wi-fi";
    command = ["noctalia" "msg" "wifi-toggle"];
  };
  "XF86MonBrightnessUp" = {
    description = "Increase brightness";
    command = ["noctalia" "msg" "brightness-up"];
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86MonBrightnessDown" = {
    description = "Decrease brightness";
    command = ["noctalia" "msg" "brightness-down"];
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86AudioRaiseVolume" = {
    description = "Increase volume";
    command = ["noctalia" "msg" "volume-up"];
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86AudioLowerVolume" = {
    description = "Decrease volume";
    command = ["noctalia" "msg" "volume-down"];
    allowWhenLocked = true;
    repeat = true;
  };
  "Ctrl+XF86AudioRaiseVolume" = {
    description = "Increase volume by 1%";
    command = ["noctalia" "msg" "volume-up" "1"];
    allowWhenLocked = true;
    repeat = true;
  };
  "Ctrl+XF86AudioLowerVolume" = {
    description = "Decrease volume by 1%";
    command = ["noctalia" "msg" "volume-down" "1"];
    allowWhenLocked = true;
    repeat = true;
  };
  "XF86AudioMute" = {
    description = "Mute audio";
    command = ["noctalia" "msg" "volume-mute"];
    allowWhenLocked = true;
  };
  "XF86AudioMicMute" = {
    description = "Mute microphone";
    command = ["noctalia" "msg" "mic-mute"];
    allowWhenLocked = true;
  };
  "XF86AudioPlay" = {
    description = "Toggle media play/pause";
    command = ["noctalia" "msg" "media" "toggle"];
    allowWhenLocked = true;
  };
  "XF86AudioPrev" = {
    description = "Move to the previous track";
    command = ["noctalia" "msg" "media" "previous"];
    allowWhenLocked = true;
  };
  "XF86AudioNext" = {
    description = "Move to the next track";
    command = ["noctalia" "msg" "media" "next"];
    allowWhenLocked = true;
  };
  "Mod+Ctrl+D" = {
    description = "Power off all monitors via DPMS";
    command = ["noctalia" "msg" "dpms-off"];
    allowWhenLocked = true;
  };
}
