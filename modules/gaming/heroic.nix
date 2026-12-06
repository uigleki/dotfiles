let
  configDir = ".config/heroic";
  language = "zh_Hans";
in
{
  homeManager.modules.desktop =
    { pkgs, ... }:
    {
      home = {
        # both files also hold store logins, the library and window geometry
        mutableSettings = {
          "${configDir}/config.json" = {
            format = "json";

            settings.defaultSettings = {
              inherit language;
              addStartMenuShortcuts = true;
              autoUpdateGames = true;
              checkForUpdatesOnStartup = false;
              exitToTray = true;
              useGameMode = true;
            };
          };

          # the frontend and Epic's --language read the language from here, not from config.json
          "${configDir}/store/config.json" = {
            format = "json";

            settings = {
              inherit language;
              theme = "nord-light";
            };
          };
        };

        packages = [ pkgs.heroic ];

        preservation = {
          "/cache".directories = [
            "${configDir}/tools" # Wine, Proton and DXVK builds
            ".local/share/umu" # the Steam Runtime that Heroic runs Proton in
            ".local/state/Heroic" # launch logs
            "Games" # Heroic's install directory
          ];

          "/persist".directories = [ configDir ]; # store logins and game settings
        };
      };

      services.ludusavi.settings.roots = [
        {
          path = "~/${configDir}";
          store = "heroic";
        }
      ];
    };
}
