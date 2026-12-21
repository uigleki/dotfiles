{ config, ... }:
let
  stateDir = ".local/state/syncthing";
in
{
  homeManager.modules = {
    network = {
      home.preservation."/persist".directories = [
        # Device keys; a new identity re-pairs every device
        {
          directory = stateDir;
          mode = "0700";
        }
        config.user.dirs.sync
      ];

      services.syncthing = {
        enable = true;

        # Devices and folders come from the introducer
        overrideDevices = false;
        overrideFolders = false;

        settings.options = {
          crashReportingEnabled = false;
          urAccepted = -1;
        };
      };

      systemd.user = {
        # Read-only, so a folder added outside Sync fails instead of writing into a tmpfs that vanishes.
        services.syncthing.Service = {
          BindPaths = [
            "%h/${stateDir}"
            "%h/${config.user.dirs.sync}"
          ];
          TemporaryFileSystem = "%h:ro";
        };

        # A missing bind source fails the unit, and inside the sandbox Syncthing cannot create it.
        tmpfiles.rules = [
          "d %h/${stateDir} 0700 - - -"
          "d %h/${config.user.dirs.sync} - - - -"
        ];
      };
    };

    desktop = {
      home.preservation."/persist".files = [
        # Qt replaces its settings by rename, which a bind-mounted file refuses.
        {
          file = ".config/syncthingtray.ini";
          how = "symlink";
        }
      ];

      services.syncthing.tray.enable = true;
    };
  };
}
