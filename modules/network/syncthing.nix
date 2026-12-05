{ config, ... }:
{
  homeManager.modules = {
    network = {
      home.preservation."/persist".directories = [
        # device keys; a new identity re-pairs every device
        {
          directory = ".local/state/syncthing";
          mode = "0700";
        }
        config.user.dirs.sync # the folders it shares
      ];

      services.syncthing = {
        enable = true;

        # devices and folders come from the introducer
        overrideDevices = false;
        overrideFolders = false;

        settings.options = {
          crashReportingEnabled = false;
          urAccepted = -1;
        };
      };
    };

    desktop = {
      home.preservation."/persist".files = [
        # Qt replaces its settings by rename, which a bind-mounted file refuses
        {
          file = ".config/syncthingtray.ini";
          how = "symlink";
        }
      ];

      services.syncthing.tray.enable = true;
    };
  };
}
