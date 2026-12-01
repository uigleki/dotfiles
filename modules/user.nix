{ config, lib, ... }:
let
  inherit (lib) mkOption types;
  inherit (types) singleLineStr;
in
{
  options.user = {
    # relative to home
    dirs = lib.genAttrs [
      "flake"
      "sync"
      "wallpapers"
      "ludusavi"
    ] (_: mkOption { type = singleLineStr; });
    gitName = mkOption { type = singleLineStr; };
    gitEmail = mkOption { type = singleLineStr; };
    musicDirs = mkOption { type = types.attrsOf singleLineStr; }; # relative to home
    sshKeys = mkOption { type = types.listOf singleLineStr; };
    stateVersion = mkOption { type = singleLineStr; };
    timeZone = mkOption { type = singleLineStr; };
    uid = mkOption { type = types.ints.unsigned; };
    username = mkOption { type = singleLineStr; };
  };

  config.user = {
    # retuned often: bumped by hand after the release inputs in flake.nix, once the defaults it gates change nothing here;
    # no host runs services whose data depends on it
    stateVersion = "26.11";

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

    # also the clock for every timer, e.g. auto-upgrade at 04:40
    timeZone = "Asia/Shanghai";
    # changing this would break ownership of all existing files
    uid = 1000;
    username = "u";
  };
}
