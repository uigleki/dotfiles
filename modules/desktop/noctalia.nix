{ config, ... }:
let
  inherit (config) user;
in
{
  homeManager.modules.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      barPosition = "bottom";
    in
    {
      home = {
        packages = [ pkgs.adw-gtk3 ]; # the gtk templates select this theme
        persistence."/persist".directories = [ ".local/state/noctalia" ]; # settings, clipboard and notification history
      };

      programs.noctalia = {
        enable = true;

        settings = {
          bar.default = {
            margin_ends = 0;
            position = barPosition;
            radius = 0;

            start = [
              "launcher"
              "workspaces"
              "taskbar"
            ];

            center = [ ];

            end = [
              "media"
              "privacy"
              "network_tx"
              "network_rx"
              "cpu"
              "ram"
              "disk"
              "tray"
              "notifications"
              "clipboard"
              "network"
              "bluetooth"
              "volume"
              "brightness"
              "battery"
              "clock"
              "control-center"
              "session"
            ];
          };

          idle = {
            behavior = {
              lock = {
                action = "lock";
                timeout = 270;
              };

              screen-off = {
                action = "screen_off";
                locked_timeout = 5; # the fade still runs, hidden behind the lock screen
                timeout = 270;
              };
            };

            behavior_order = [
              # the lock screen flashes before the display goes dark when lock runs first
              "screen-off"
              "lock"
            ];

            pre_action_fade_seconds = 30;
          };

          lockscreen = {
            blur_intensity = 0;
            tint_intensity = 0;
          };

          # noctalia saves this section into its state settings.toml, which overrides edits here until deleted
          lockscreen_widgets = {
            enabled = true;

            widget =
              let
                width = 1920;

                clock = {
                  type = "clock";
                  cx = width / 2;
                  # cx and cy scale from this size to the actual output
                  placement_width = width;
                  placement_height = 1080;
                  # clocks have no font size; the content is scaled to fit this box
                  box_width = 800;

                  settings = {
                    background = false;
                    color = "#ffffff";
                  };
                };
              in
              {
                time = lib.recursiveUpdate clock {
                  cy = 330;
                  box_height = 200;
                };

                date = lib.recursiveUpdate clock {
                  cy = 460;
                  box_height = 40;
                  settings.format = "{:%A, %B %d}";
                };
              };
          };

          location = {
            custom_schedule = true;
            sunrise = "06:00";
            sunset = "18:00";
          };

          nightlight = {
            enabled = true;
            temperature_night = 4500;
          };

          notification.position = "${barPosition}_right";
          osd.position = "${barPosition}_center";

          shell = {
            greeter_sync.auto_sync = true;
            offline_mode = true;

            panel = {
              control_center_placement = "floating";
              open_near_click_control_center = true;
              session_placement = "floating";
              open_near_click_session = true;
              wallpaper_placement = "floating";
              open_near_click_wallpaper = true;
            };

            polkit_agent = true;
            readline_shortcuts = true;
            setup_wizard_enabled = false;
          };

          theme = {
            builtin = "Catppuccin";
            mode = "light";

            templates.builtin_ids = [
              "gtk3"
              "gtk4"
              "niri"
              "qt"
            ];
          };

          wallpaper = {
            automation = {
              enabled = true;
              interval_seconds = 3600;
              recursive = true;
            };

            directory = "${config.home.homeDirectory}/${user.dirs.wallpapers}";
            transition_on_startup = true;
          };

          weather.enabled = false; # its card only shows "No location set"

          widget = {
            battery.hide_when_full = true;
            brightness.show_label = false;
            clock.tooltip_format = "{:%Y-%m-%d %A}";

            disk = {
              type = "sysmon";
              stat = "disk_free";
            };

            media.hide_when_no_media = true;
            network.show_label = false;
            network_rx.network_speed_compact = true;
            network_tx.network_speed_compact = true;
            privacy.hide_inactive = true;
            taskbar.show_window_title = true;
          };
        };

        systemd.enable = true;
      };

      wayland.windowManager.niri.settings = {
        # written by the niri template, so missing until Noctalia first runs
        include = {
          _args = [ "noctalia.kdl" ];
          _props.optional = true;
        };

        _children = [
          {
            layer-rule = {
              match._props.namespace = "^noctalia-wallpaper";
              place-within-backdrop = true;
            };
          }
          {
            layer-rule = {
              _children = [
                { match._props.namespace = "^noctalia-notification$"; }
                # the clipboard history and polkit prompt open as panels
                { match._props.namespace = "^noctalia-(attached-)?panel$"; }
              ];

              block-out-from = "screencast";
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
        ];
      };

      # the qt template only writes the palette; qt6ct has to be pointed at it
      qt.qt6ctSettings.Appearance = {
        color_scheme_path = "${config.xdg.configHome}/qt6ct/colors/noctalia.conf";
        custom_palette = true;
        style = "Fusion";
      };
    };
}
