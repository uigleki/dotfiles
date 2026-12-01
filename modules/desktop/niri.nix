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
        # the NixOS module already installs niri's units and portal config
        portalPackage = null;
        systemd.enable = false;

        settings = {
          cursor.hide-when-typing = { };

          # lets the shell focus a window it opens from the launcher or a notification
          debug.honor-xdg-activation-with-invalid-serial = { };
          gestures.hot-corners.off = { };
          hotkey-overlay.skip-at-startup = { };

          # Noctalia's niri template writes the focus ring colors here, creating the file only at first login
          include = {
            _args = [ "noctalia.kdl" ];
            _props.optional = true;
          };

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

          # Noctalia's stationary wallpaper: its layer sits on the backdrop and shows through the transparent workspaces
          layout.background-color = "transparent";
          # the wallpaper covers the backdrop, so this shows only at login, until Noctalia fades the wallpaper in
          overview.backdrop-color = "#000000";
          prefer-no-csd = { };

          _children = [
            {
              layer-rule = {
                match._props.namespace = "^noctalia-wallpaper";
                place-within-backdrop = true;
              };
            }
            {
              # noctalia-panel is matched for the clipboard history and polkit prompt
              layer-rule = {
                _children = [
                  { match._props.namespace = "^noctalia-notification$"; }
                  { match._props.namespace = "^noctalia-(attached-)?panel$"; }
                ];

                block-out-from = "screencast";
              };
            }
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
              # Steam's notifications skip the notification daemon and open as floating windows mid-screen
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
                match._props.app-id = "dev.noctalia.Noctalia";
                default-column-width.fixed = 1080;
                default-window-height.fixed = 920;
                open-floating = true;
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
