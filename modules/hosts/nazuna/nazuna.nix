{ config, ... }:
let
  nixos = config.nixos.modules;
in
{
  nixos.configurations.nazuna = {
    imports = with nixos; [
      ./_hardware-configuration.nix
      auto-upgrade
      disko-btrfs
      impermanence
      server
      systemd-boot
    ];

    boot = {
      binfmt.emulatedSystems = [ "x86_64-linux" ];
      loader.timeout = 0;
    };

    deploy.remoteBuild = true; # the desktop cannot build aarch64
    disko.devices.disk.main.device = "/dev/sda";
  };
}
