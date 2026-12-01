{ config, ... }:
let
  nazuna = config.flake.nixosConfigurations.nazuna.config;
  nixos = config.nixos.modules;
in
{
  flake.deploy.nodes.nazuna = {
    hostname = nazuna.networking.hostName;

    profiles.system = {
      path = nazuna.system.build.toplevel;
      remoteBuild = true; # the desktop cannot build aarch64
      sshUser = nazuna.user.username;
      user = "root";
    };
  };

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

    disko.devices.disk.main.device = "/dev/sda";
  };
}
