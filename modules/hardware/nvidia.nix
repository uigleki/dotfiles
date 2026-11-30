{ lib, ... }:
{
  nixos.modules.nvidia = {
    hardware.nvidia = {
      open = lib.mkDefault true;
      powerManagement.enable = true;
    };

    nixpkgs.config.allowUnfreePackages = [
      "nvidia-settings"
      "nvidia-x11"
    ];

    services.xserver.videoDrivers = [ "nvidia" ];
  };

  homeManager.modules.nvidia.home.persistence."/persist".files = [ ".nvidia-settings-rc" ];
}
