{ config, ... }:
let
  nixos = config.nixos.modules;
in
{
  nixos.configurations.inori = {
    imports = with nixos; [
      base
      wsl
    ];

    nixpkgs.hostPlatform = "x86_64-linux";
    user.username = "nixos"; # keep WSL default to avoid home directory migration
  };
}
