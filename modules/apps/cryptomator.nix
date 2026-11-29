{
  homeManager.modules.desktop =
    { config, pkgs, ... }:
    {
      home = {
        # the same file holds the vault list and window geometry, so only the declared keys are enforced on it
        mutableSettings."${config.xdg.configHome}/Cryptomator/settings.json" = {
          format = "json";
          settings = {
            autoCloseVaults = true;
            showTrayIcon = false;
          };
        };

        packages = [ pkgs.cryptomator ];

        persistence."/persist".directories = [
          ".config/Cryptomator"
          ".local/share/Cryptomator"
        ];
      };
    };
}
