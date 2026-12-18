{ config, ... }:
let
  backups = "~/${config.user.dirs.ludusavi}";
in
{
  homeManager.modules.desktop =
    { config, lib, ... }:
    {
      # The downloaded manifest of save locations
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

      # A failed manifest update otherwise aborts the backup, even with a cached manifest.
      systemd.user.services.ludusavi.Service.ExecStart =
        lib.mkForce "${lib.getExe config.services.ludusavi.package} --try-manifest-update backup --force";
    };
}
