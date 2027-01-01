{ config, inputs, ... }:
let
  nixos = config.nixos.modules;
in
{
  # Retuned often: pinned release tag.
  # No official cache serves lzbt; pinned to a tag and on its own nixpkgs, it rebuilds only when the tag moves.
  flake-file.inputs.lanzaboote = {
    url = "github:nix-community/lanzaboote/v1.2.0";
    inputs.pre-commit.follows = "";
  };

  nixos.modules.secure-boot =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.lanzaboote.nixosModules.lanzaboote
        nixos.systemd-boot
      ];

      boot = {
        lanzaboote = {
          enable = true;

          autoEnrollKeys = {
            enable = true;
            autoReboot = true;
          };

          autoGenerateKeys.enable = true;
          bootCounting.initialTries = config.boot.loader.systemd-boot.bootCounting.tries;
          pkiBundle = "/var/lib/sbctl";
        };

        # Lanzaboote replaces systemd-boot's installer but reads its settings
        loader.systemd-boot.enable = lib.mkForce false;
      };

      environment.systemPackages = [ pkgs.sbctl ];
      # A missing key directory makes lanzaboote generate keys the firmware has never enrolled.
      preservation.preserveAt."/persist".directories = [ config.boot.lanzaboote.pkiBundle ];
    };
}
