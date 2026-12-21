{ config, ... }:
let
  nixos = config.nixos.modules;
in
{
  deploy.nodes.nazuna.remoteBuild = true; # the desktop cannot build aarch64

  nixos.configurations.nazuna = {
    imports = with nixos; [
      auto-upgrade
      disko-btrfs
      file-share
      preservation
      server
      systemd-boot
    ];

    boot = {
      binfmt.emulatedSystems = [ "x86_64-linux" ];
      loader.timeout = 0;
    };

    disko.devices.disk.main.device = "/dev/sda";
    hardware.facter.reportPath = ./nazuna.facter.json;
  };
}
