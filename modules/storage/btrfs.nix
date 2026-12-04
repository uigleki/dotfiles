{
  nixos.modules.btrfs =
    { pkgs, ... }:
    {
      environment = {
        # scrub progress, to resume and report
        persistence."/persist".directories = [ "/var/lib/btrfs" ];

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
