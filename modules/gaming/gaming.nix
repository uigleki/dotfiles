{
  nixos.modules.desktop =
    { config, ... }:
    {
      boot = {
        kernel.sysctl."vm.compaction_proactiveness" = 0; # reduce latency spikes in gaming
        kernelModules = [ "ntsync" ];
      };

      programs = {
        gamemode = {
          enable = true;
          settings.general.renice = 10;
        };

        # No capSysNice: it fails inside Heroic's and Steam's bwrap: "failed to inherit capabilities".
        gamescope.enable = true;
      };

      users.users.${config.user.username}.extraGroups = [ "gamemode" ];
    };

  homeManager.modules.desktop = {
    home.preservation."/persist".directories = [
      ".config/unity3d" # Unity games save here

      # Saves of particular games, outside any engine's default
      ".local/share/freebirdgames"
    ];

    programs.mangohud.enable = true;
  };
}
