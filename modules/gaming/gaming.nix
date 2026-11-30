{
  nixos.modules.desktop =
    { config, ... }:
    {
      boot.kernel.sysctl."vm.compaction_proactiveness" = 0; # reduce latency spikes in gaming

      programs.gamemode = {
        enable = true;
        settings.general.renice = 10;
      };

      users.users.${config.user.username}.extraGroups = [ "gamemode" ];
    };
}
