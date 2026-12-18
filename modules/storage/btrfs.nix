{
  nixos.modules.btrfs =
    { pkgs, ... }:
    {
      # chattr/lsattr, only auto-added for ext filesystems
      environment.systemPackages = [ pkgs.e2fsprogs ];

      # Scrub progress, to resume and report
      preservation.preserveAt."/persist".directories = [ "/var/lib/btrfs" ];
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
