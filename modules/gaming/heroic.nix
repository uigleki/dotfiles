{ config, ... }:
let
  inherit (config) user;
  heroic = "com.heroicgameslauncher.hgl";
in
{
  nixos.modules.desktop.services.flatpak = {
    packages = [ heroic ];
    overrides.settings.${heroic}.Context.filesystems = [ "~/${user.dirs.games}" ];
  };

  homeManager.modules.desktop =
    { config, ... }:
    let
      appDir = ".var/app/${heroic}";
      configDir = "${appDir}/config/heroic";
      dir = "${config.home.homeDirectory}/${configDir}";
      language = "zh_Hans";
    in
    {
      home.persistence = {
        "/cache".directories = [
          ".local/share/umu" # the Steam Runtime that Heroic runs Proton in
          "${appDir}/cache"
          "${configDir}/tools" # Wine, Proton and DXVK builds
          "Games" # Heroic's install directory
        ];

        "/persist".directories = [ appDir ]; # store logins and game settings
      };

      # both files also hold store logins, the library and window geometry
      mutableSettings = {
        "${dir}/config.json" = {
          format = "json";
          settings.defaultSettings = {
            inherit language;
            addStartMenuShortcuts = true;
            autoUpdateGames = true;
            exitToTray = true;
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
