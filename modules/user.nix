{ config, lib, ... }:
{
  # Only values that would be wrong for anyone else, not preferences
  options.user = {
    cachix = lib.genAttrs [
      "name"
      "publicKey"
    ] (_: lib.mkOption { type = lib.types.singleLineStr; });

    # Relative to home
    dirs = lib.genAttrs [
      "flake"
      "sync"
      "wallpapers"
      "ludusavi"
    ] (_: lib.mkOption { type = lib.types.singleLineStr; });

    gitName = lib.mkOption { type = lib.types.singleLineStr; };

    gitEmail = lib.mkOption { type = lib.types.singleLineStr; };

    # Relative to home
    musicDirs = lib.mkOption { type = lib.types.attrsOf lib.types.singleLineStr; };

    sshKeys = lib.mkOption { type = lib.types.listOf lib.types.singleLineStr; };

    stateVersion = lib.mkOption { type = lib.types.singleLineStr; };

    timeZone = lib.mkOption { type = lib.types.singleLineStr; };

    uid = lib.mkOption { type = lib.types.ints.unsigned; };

    username = lib.mkOption { type = lib.types.singleLineStr; };
  };

  config.user = {
    # Retuned often: bumped by hand after the nixpkgs and home-manager release inputs, once the defaults it gates change nothing here; no host runs services whose data depends on it.
    stateVersion = "26.11";

    # CI pushes to it with the CACHIX_AUTH_TOKEN secret.
    cachix = {
      name = "uigleki";
      publicKey = "uigleki.cachix.org-1:nerJlMtMn8Te5pu4/80Ks4X4tbyosFrQ/IjPhleFHQw=";
    };

    dirs = rec {
      flake = "Projects/dotfiles";
      sync = "Sync"; # must contain Syncthing's folders
      wallpapers = "${sync}/a/images/wallpapers/desktop";
      ludusavi = "${sync}/ludusavi";
    };

    gitName = "Ray";
    gitEmail = "30580339+uigleki@users.noreply.github.com";

    musicDirs = {
      a = "${config.user.dirs.sync}/a/music";
      aa = "${config.user.dirs.sync}/aa/music";
    };

    sshKeys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMTmqHPV6+E/bpC3LuQ/lA6sWB9KuCQ+IQDkj6R8f7rU u@akira"
    ];

    timeZone = "Asia/Shanghai"; # also the clock for every timer, e.g. auto-upgrade at 04:40
    uid = 1000; # changing this would break ownership of all existing files
    username = "u";
  };
}
