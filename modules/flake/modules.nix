{ config, lib, ... }:
let
  names = [
    # keep-sorted start
    "auto-upgrade"
    "base"
    "btrfs"
    "cloudflared"
    "desktop"
    "disko-btrfs"
    "disko-btrfs-luks"
    "file-share"
    "hardening"
    "network"
    "nvidia"
    "preservation"
    "secrets"
    "secure-boot"
    "server"
    "snapshots"
    "systemd-boot"
    "tpm-unlock"
    "wsl"
    # keep-sorted end

    # keep-sorted start
    "android"
    "dart"
    "go"
    "godot"
    "rust"
    # keep-sorted end
  ];

  # The key lets a module imported along two paths apply once.
  option =
    name:
    lib.mkOption {
      type = lib.types.deferredModule;
      default = { };
      apply = module: {
        key = name;
        imports = [ module ];
      };
    };
in
{
  options = {
    nixos.modules = lib.genAttrs names option;

    homeManager.modules = lib.genAttrs names option;
  };

  config.nixos.modules = lib.mapAttrs (
    _: module:
    { config, ... }:
    {
      home-manager.users.${config.user.username}.imports = [ module ];
    }
  ) config.homeManager.modules;
}
