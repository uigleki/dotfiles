{ config, ... }:
let
  inherit (config) user;
  heroic = "com.heroicgameslauncher.hgl";
  backups = "~/${user.dirs.ludusavi}";
in
{
  nixos.modules.desktop = {
    boot.kernel.sysctl."vm.compaction_proactiveness" = 0; # reduce latency spikes in gaming

    nixpkgs.config.allowUnfreePackages = [
      "steam"
      "steam-unwrapped"
    ];

    programs = {
      gamemode = {
        enable = true;
        settings.general.renice = 10;
      };

      steam = {
        enable = true;
        localNetworkGameTransfers.openFirewall = true;
        remotePlay.openFirewall = true;
      };
    };

    services.flatpak = {
      packages = [ heroic ];
      overrides.settings.${heroic}.Context.filesystems = [ "~/${user.dirs.games}" ];
    };

    users.users.${user.username}.extraGroups = [ "gamemode" ];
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
          ".config/ludusavi" # the downloaded manifest of save locations
          ".local/share/Steam"
          ".local/share/umu" # the Steam Runtime that Heroic runs Proton in
          ".steam"
          ".var/app/${heroic}/cache"
          ".var/app/${heroic}/config/heroic/tools" # Wine, Proton and DXVK builds
          "Games" # Heroic's install directory
        ];

        "/persist".directories = [
          ".config/unity3d" # Unity games save here
          ".local/share/Steam/userdata" # local saves and per-game settings
          ".var/app/${heroic}" # store logins and game settings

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

          roots = [
            {
              path = "~/.local/share/Steam";
              store = "steam";
            }
            {
              path = "~/.var/app/${heroic}/config/heroic";
              store = "heroic";
            }
          ];
        };
      };

      systemd.user.timers.ludusavi.Timer.Persistent = true;
    };
}
