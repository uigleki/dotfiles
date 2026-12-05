let
  configDir = ".config/Cryptomator";
in
{
  homeManager.modules.desktop =
    { pkgs, ... }:
    {
      home = {
        packages = [ pkgs.cryptomator ];

        preservation."/persist".directories = [
          configDir
          ".local/share/Cryptomator"
        ];
      };

      # the same file holds the vault list and window geometry
      mutableSettings."${configDir}/settings.json" = {
        format = "json";

        settings = {
          autoCloseVaults = true;
          showTrayIcon = false;
        };
      };
    };
}
