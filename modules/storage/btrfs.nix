{
  nixos.modules.btrfs =
    { pkgs, ... }:
    {
      environment = {
        persistence."/persist".directories = [ "/var/lib/btrfs" ]; # scrub progress, to resume and report
        systemPackages = [ pkgs.e2fsprogs ]; # chattr/lsattr, only auto-added for ext filesystems
      };

      services.btrfs.autoScrub.enable = true;

      systemd = {
        services.btrfs-stats = {
          description = "Check btrfs device error counters";
          path = [ pkgs.btrfs-progs ];
          serviceConfig.Type = "oneshot";
          script = "btrfs device stats --check /";
          startAt = "daily";
        };

        timers.btrfs-stats.timerConfig.Persistent = true;
      };
    };
}
