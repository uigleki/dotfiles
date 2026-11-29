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
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dir = "${config.home.homeDirectory}/.var/app/${heroic}/config/heroic";

      merge =
        file: settings:
        let
          json = pkgs.writeText "heroic-settings.json" (builtins.toJSON settings);
        in
        ''
          if [ -e ${lib.escapeShellArg file} ]; then
            run ${pkgs.runtimeShell} -c '${lib.getExe pkgs.jq} -s ".[0] * .[1]" "$1" "$2" > "$1.tmp" && mv "$1.tmp" "$1"' \
              _ ${lib.escapeShellArg file} ${json}
          else
            run install -D -m 644 ${json} ${lib.escapeShellArg file}
          fi
        '';
    in
    {
      # both files also hold store logins, the library and window geometry, so only the declared keys are enforced on them
      home.activation.heroicSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] (
        merge "${dir}/config.json" {
          defaultSettings = {
            addStartMenuShortcuts = true;
            autoUpdateGames = true;
            exitToTray = true;
            language = "zh_Hans";
          };
        }
        # the frontend and Epic's --language read the language from here, not from config.json
        + merge "${dir}/store/config.json" {
          language = "zh_Hans";
          theme = "nord-light";
        }
      );

      home.persistence = {
        "/cache".directories = [
          ".local/share/umu" # the Steam Runtime that Heroic runs Proton in
          ".var/app/${heroic}/cache"
          ".var/app/${heroic}/config/heroic/tools" # Wine, Proton and DXVK builds
          "Games" # Heroic's install directory
        ];

        "/persist".directories = [ ".var/app/${heroic}" ]; # store logins and game settings
      };

      services.ludusavi.settings.roots = [
        {
          path = "~/.var/app/${heroic}/config/heroic";
          store = "heroic";
        }
      ];
    };
}
