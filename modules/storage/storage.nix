{
  nixos.modules.desktop = {
    boot.supportedFilesystems = [ "ntfs" ];
    environment.persistence."/persist".directories = [ "/var/lib/udisks2" ];

    services = {
      smartd = {
        enable = true;
        notifications.systembus-notify.enable = true;
      };

      udisks2.settings."mount_options.conf".defaults.btrfs_defaults = "compress=zstd,noatime";
    };
  };
}
