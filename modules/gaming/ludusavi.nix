{ config, ... }:
let
  backups = "~/${config.user.dirs.ludusavi}";
in
{
  homeManager.modules.desktop = {
    home.persistence = {
      "/cache".directories = [ ".config/ludusavi" ]; # the downloaded manifest of save locations

      "/persist".directories = [
        ".config/unity3d" # Unity games save here

        # saves of particular games, outside any engine's default
        ".local/share/freebirdgames"
      ];
    };

    services.ludusavi = {
      enable = true;

      settings = {
        backup = {
          onlyConstructive = true;
          path = backups;

          retention = {
            full = 2;
            differential = 2;
          };
        };

        release.check = false;
        restore.path = backups;
      };
    };

    systemd.user.timers.ludusavi.Timer.Persistent = true;
  };
}
