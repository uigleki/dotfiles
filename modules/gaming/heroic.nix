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
      dir = "${config.home.homeDirectory}/.var/app/${heroic}/config/heroic";
      language = "zh_Hans";
    in
    {
      home.persistence = {
        "/cache".directories = [
          ".local/share/umu" # the Steam Runtime that Heroic runs Proton in
          ".var/app/${heroic}/cache"
          ".var/app/${heroic}/config/heroic/tools" # Wine, Proton and DXVK builds
          "Games" # Heroic's install directory
        ];

        "/persist".directories = [ ".var/app/${heroic}" ]; # store logins and game settings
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
          path = "~/.var/app/${heroic}/config/heroic";
          store = "heroic";
        }
      ];
    };
}
