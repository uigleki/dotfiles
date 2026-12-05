{
  nixos.modules.nvidia = {
    hardware.nvidia = {
      open = true;
      powerManagement.enable = true;
    };

    nixpkgs.config.allowUnfreePackages = [
      "nvidia-settings"
      "nvidia-x11"
    ];

    services.xserver.videoDrivers = [ "nvidia" ];
  };

  homeManager.modules.nvidia.home.preservation."/persist".files = [ ".nvidia-settings-rc" ];
}
