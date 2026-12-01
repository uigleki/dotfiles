{ lib, ... }:
let
  noctalia = args: {
    spawn = [
      "noctalia"
      "msg"
    ]
    ++ args;
  };

  withProps = props: action: action // { _props = (action._props or { }) // props; };
  titled = title: withProps { hotkey-overlay-title = title; };
  once = withProps { repeat = false; };
  whenLocked = withProps { allow-when-locked = true; };
  throttled = withProps { cooldown-ms = 150; };

  directions = {
    Left = "left";
    Down = "down";
    Up = "up";
    Right = "right";
    H = "left";
    J = "down";
    K = "up";
    L = "right";
  };

  column = dir: if dir == "left" || dir == "right" then "column-${dir}" else "window-${dir}";

  workspaceKeys = {
    Page_Down = "down";
    Page_Up = "up";
    U = "down";
    I = "up";
  };

  columnWheels = {
    WheelScrollRight = "right";
    WheelScrollLeft = "left";
    "Shift+WheelScrollDown" = "right";
    "Shift+WheelScrollUp" = "left";
  };
in
{
  # Mod+Space belongs to fcitx5, which switches input methods with it
  homeManager.modules.desktop.wayland.windowManager.niri.settings.binds = lib.mergeAttrsList [
    {
      "Mod+Shift+Slash".show-hotkey-overlay = { };

      "Mod+Return" = titled "Open a Terminal: kitty" {
        spawn = [
          "kitty"
          "--single-instance"
        ];
      };

      "Mod+Z" = titled "Open the Browser: Firefox" { spawn = [ "firefox" ]; };
      "Mod+X" = titled "Open the Editor: Zed" { spawn = [ "zeditor" ]; };
      "Mod+E" = titled "Open the File Manager: Nautilus" { spawn = [ "nautilus" ]; };

      "Mod+D" = once (
        titled "Run an Application" (noctalia [
          "panel-toggle"
          "launcher"
        ])
      );

      "Mod+S" = once (
        titled "Control Center" (noctalia [
          "panel-toggle"
          "control-center"
        ])
      );

      "Mod+Shift+Comma" = once (titled "Settings" (noctalia [ "settings-toggle" ]));

      "Mod+V" = once (
        titled "Clipboard History" (noctalia [
          "panel-toggle"
          "clipboard"
        ])
      );

      "Super+Alt+L" = once (
        titled "Lock the Screen" (noctalia [
          "session"
          "lock"
        ])
      );

      "XF86AudioRaiseVolume" = whenLocked (noctalia [ "volume-up" ]);
      "XF86AudioLowerVolume" = whenLocked (noctalia [ "volume-down" ]);
      "XF86AudioMute" = once (whenLocked (noctalia [ "volume-mute" ]));
      "XF86AudioMicMute" = once (whenLocked (noctalia [ "mic-mute" ]));
      "XF86MonBrightnessUp" = whenLocked (noctalia [ "brightness-up" ]);
      "XF86MonBrightnessDown" = whenLocked (noctalia [ "brightness-down" ]);
      "XF86AudioPlay" = once (
        whenLocked (noctalia [
          "media"
          "toggle"
        ])
      );
      "XF86AudioStop" = once (
        whenLocked (noctalia [
          "media"
          "stop"
        ])
      );
      "XF86AudioPrev" = once (
        whenLocked (noctalia [
          "media"
          "previous"
        ])
      );
      "XF86AudioNext" = once (
        whenLocked (noctalia [
          "media"
          "next"
        ])
      );

      "Mod+O" = once { toggle-overview = { }; };
      "Mod+Q" = once { close-window = { }; };

      "Mod+Home".focus-column-first = { };
      "Mod+End".focus-column-last = { };
      "Mod+Ctrl+Home".move-column-to-first = { };
      "Mod+Ctrl+End".move-column-to-last = { };

      "Mod+WheelScrollDown" = throttled { focus-workspace-down = { }; };
      "Mod+WheelScrollUp" = throttled { focus-workspace-up = { }; };
      "Mod+Ctrl+WheelScrollDown" = throttled { move-column-to-workspace-down = { }; };
      "Mod+Ctrl+WheelScrollUp" = throttled { move-column-to-workspace-up = { }; };

      "Mod+BracketLeft".consume-or-expel-window-left = { };
      "Mod+BracketRight".consume-or-expel-window-right = { };
      "Mod+Comma".consume-window-into-column = { };
      "Mod+Period".expel-window-from-column = { };

      "Mod+R".switch-preset-column-width = { };
      "Mod+Shift+R".switch-preset-column-width-back = { };
      "Mod+Ctrl+Shift+R".switch-preset-window-height = { };
      "Mod+Ctrl+R".reset-window-height = { };
      "Mod+F".maximize-column = { };
      "Mod+Shift+F".fullscreen-window = { };
      "Mod+M".maximize-window-to-edges = { };
      "Mod+Ctrl+F".expand-column-to-available-width = { };
      "Mod+C".center-column = { };
      "Mod+Ctrl+C".center-visible-columns = { };

      "Mod+Minus".set-column-width = "-10%";
      "Mod+Equal".set-column-width = "+10%";
      "Mod+Shift+Minus".set-window-height = "-10%";
      "Mod+Shift+Equal".set-window-height = "+10%";

      "Mod+Ctrl+V".toggle-window-floating = { };
      "Mod+Shift+V".switch-focus-between-floating-and-tiling = { };
      "Mod+W".toggle-column-tabbed-display = { };

      "Print".screenshot = { };
      "Ctrl+Print".screenshot-screen = { };
      "Alt+Print".screenshot-window = { };
      "Mod+Shift+S" = once (titled "Screenshot and Annotate" (noctalia [ "screenshot-annotate" ]));

      "Mod+Escape" = {
        _props.allow-inhibiting = false;
        toggle-keyboard-shortcuts-inhibit = { };
      };

      "Mod+Shift+E" = once (
        titled "Session Menu" (noctalia [
          "panel-toggle"
          "session"
        ])
      );

      "Ctrl+Alt+Delete".quit = { };
      "Mod+Shift+P".power-off-monitors = { };
    }

    (lib.concatMapAttrs (key: dir: {
      "Mod+${key}"."focus-${column dir}" = { };
      "Mod+Ctrl+${key}"."move-${column dir}" = { };
      "Mod+Shift+${key}"."focus-monitor-${dir}" = { };
      "Mod+Shift+Ctrl+${key}"."move-column-to-monitor-${dir}" = { };
    }) directions)

    (lib.concatMapAttrs (key: dir: {
      "Mod+${key}"."focus-workspace-${dir}" = { };
      "Mod+Ctrl+${key}"."move-column-to-workspace-${dir}" = { };
      "Mod+Shift+${key}"."move-workspace-${dir}" = { };
    }) workspaceKeys)

    (lib.concatMapAttrs (key: dir: {
      "Mod+${key}"."focus-column-${dir}" = { };
      "Mod+Ctrl+${key}"."move-column-${dir}" = { };
    }) columnWheels)

    (lib.mergeAttrsList (
      map (n: {
        "Mod+${toString n}".focus-workspace = n;
        "Mod+Ctrl+${toString n}".move-column-to-workspace = n;
      }) (lib.range 1 9)
    ))
  ];
}
