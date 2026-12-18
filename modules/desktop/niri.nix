{
  nixos.modules.desktop = {
    programs.niri.enable = true;
    services.libinput.enable = true; # on Wayland this only installs libinput's udev rules
  };

  homeManager.modules.desktop =
    { osConfig, ... }:
    {
      wayland.windowManager.niri = {
        enable = true;
        inherit (osConfig.programs.niri) package;
        # The NixOS module already installs niri's units and portal config.
        portalPackage = null;
        systemd.enable = false;

        settings = {
          cursor.hide-when-typing = { };

          # Apps such as Discord and Telegram activate themselves with an invalid serial when their tray icon or notification is clicked.
          debug.honor-xdg-activation-with-invalid-serial = { };
          gestures.hot-corners.off = { };
          hotkey-overlay.skip-at-startup = { };

          input = {
            keyboard = {
              numlock = { };
              repeat-delay = 250;
              repeat-rate = 30;
            };

            touchpad = {
              disabled-on-external-mouse = { };
              dwt = { };
              natural-scroll = { };
              tap = { };
            };
          };

          # Lets the backdrop wallpaper show through the workspaces
          layout.background-color = "transparent";
          # Hidden behind the wallpaper except while it fades in at login, so the fade starts from black.
          overview.backdrop-color = "#000000";
          prefer-no-csd = { };

          _children = [
            {
              window-rule = {
                clip-to-geometry = true;
                draw-border-with-background = false;
                geometry-corner-radius = 12;
              };
            }
            {
              window-rule = {
                match._props = {
                  app-id = "firefox$";
                  title = "^Picture-in-Picture$";
                };

                open-floating = true;
              };
            }
            {
              # Steam's notifications skip the notification daemon and open as floating windows mid-screen.
              window-rule = {
                match._props = {
                  app-id = "steam";
                  title = "^notificationtoasts_\\d+_desktop$";
                };

                default-floating-position._props = {
                  relative-to = "bottom-right";
                  x = 10;
                  y = 10;
                };

                open-focused = false;
              };
            }
            {
              window-rule = {
                match._props.app-id = "^gcr-prompter$";
                block-out-from = "screencast";
              };
            }
          ];
        };
      };
    };
}
