{ config, inputs, ... }:
{
  flake-file.inputs.home-manager = {
    url = "github:nix-community/home-manager/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };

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
      # the previous generation, so boot restarts only changed units
      preservation."/cache".directories = [ ".local/state/home-manager" ];
    };

    xdg.enable = true;
  };
}
