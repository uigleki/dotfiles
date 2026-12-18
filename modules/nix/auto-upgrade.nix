{ config, inputs, ... }:
{
  nixos.modules.auto-upgrade.system.autoUpgrade = {
    enable = true;
    allowReboot = true;

    # Only nixpkgs floats past the lock: the stable channel is where security fixes land.
    flags = [
      "--override-input"
      "nixpkgs"
      config.flake-file.inputs.nixpkgs.url
    ];

    flake = inputs.self.outPath;
    upgrade = false; # --upgrade only updates channels
  };
}
