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

        gamescope.enable = true; # no capSysNice: it fails inside Heroic's and Steam's bwrap: "failed to inherit capabilities"
      };

      users.users.${config.user.username}.extraGroups = [ "gamemode" ];
    };

  homeManager.modules.desktop = {
    home.persistence."/persist".directories = [
      ".config/unity3d" # Unity games save here

      # saves of particular games, outside any engine's default
      ".local/share/freebirdgames"
    ];

    programs.mangohud.enable = true;
  };
}
