{ config, ... }:
let
  nixos = config.nixos.modules;
in
{
  nixos.configurations.akira = {
    imports = with nixos; [
      desktop
      disko-btrfs-luks
      nvidia
      preservation
      snapshots
      tpm-unlock

      android
      dart
      go
      godot
      rust
    ];

    boot.loader.timeout = 1;
    disko.devices.disk.main.device = "/dev/nvme0n1";
    hardware.facter.reportPath = ./akira.facter.json;

    home-manager.sharedModules = [
      {
        wayland.windowManager.niri.settings.output = {
          _args = [ "eDP-1" ];
          scale = 1.25;
        };
      }
    ];

    hardware.nvidia = {
      powerManagement.finegrained = true;

      prime = {
        amdgpuBusId = "PCI:5:0:0";
        nvidiaBusId = "PCI:1:0:0";

        offload = {
          enable = true; # Proton games pick the dGPU through DXVK and VKD3D without nvidia-offload
          enableOffloadCmd = true;
        };
      };
    };
  };
}
