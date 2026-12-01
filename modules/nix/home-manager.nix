{ config, inputs, ... }:
{
  nixos.modules.base = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
    };
  };

  homeManager.modules.base = {
    home = {
      inherit (config.user) stateVersion;
      preferXdgDirectories = true;
      persistence."/cache".directories = [ ".local/state/home-manager" ]; # the previous generation, so boot restarts only changed units
    };

    xdg.enable = true;
  };
}
