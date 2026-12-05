{ config, ... }:
let
  nixos = config.nixos.modules;
in
{
  nixos.modules.server.imports = with nixos; [
    base
    hardening
    network
    secrets
  ];
}
