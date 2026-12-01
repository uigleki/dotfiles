{
  homeManager.modules.desktop =
    { config, pkgs, ... }:
    let
      configDir = ".config/heroic";
      dir = "${config.xdg.configHome}/heroic";
      language = "zh_Hans";
    in
    {
      home = {
        packages = [ pkgs.heroic ];

        persistence = {
          "/cache".directories = [
            ".local/share/umu" # the Steam Runtime that Heroic runs Proton in
            ".local/state/Heroic" # launch logs
            "${configDir}/tools" # Wine, Proton and DXVK builds
            "Games" # Heroic's install directory
          ];

          "/persist".directories = [ configDir ]; # store logins and game settings
        };
      };

      # both files also hold store logins, the library and window geometry
      mutableSettings = {
        "${dir}/config.json" = {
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
        "${dir}/store/config.json" = {
          format = "json";
          settings = {
            inherit language;
            theme = "nord-light";
          };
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
