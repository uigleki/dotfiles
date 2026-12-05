{ config, ... }:
let
  backups = "~/${config.user.dirs.ludusavi}";
in
{
  homeManager.modules.desktop = {
    # the downloaded manifest of save locations
    home.preservation."/cache".directories = [ ".config/ludusavi" ];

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
  };
}
