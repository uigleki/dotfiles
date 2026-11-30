{ config, ... }:
let
  nixos = config.nixos.modules;
in
{
  nixos.configurations.akira = {
    imports = [
      ./_hardware-configuration.nix
      nixos.desktop
      nixos.disko-btrfs-luks
      nixos.impermanence
      nixos.nvidia
      nixos.snapshots
      nixos.tpm-unlock
    ];

    boot.loader.timeout = 1;
    disko.devices.disk.main.device = "/dev/nvme0n1";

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
