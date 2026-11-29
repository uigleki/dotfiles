{ config, inputs, ... }:
let
  inherit (config) user;
in
{
  nixos.modules.base = {
    nix = {
      channel.enable = false;

      settings = {
        auto-optimise-store = true;

        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };
    };

    nixpkgs.overlays = [
      # expose unstable packages as pkgs.unstable.*, sharing the unfree allowlist
      (final: _: {
        unstable = import inputs.nixpkgs-unstable {
          inherit (final) config;
          inherit (final.stdenv.hostPlatform) system;
        };
      })
    ];

    programs.nix-ld.enable = true;
    system.stateVersion = user.stateVersion;
    systemd.tmpfiles.settings.remove-channels."/nix/var/nix/profiles/per-user/root/channels*".R = { };
  };

  homeManager.modules.base.home.persistence."/persist".directories = [ ".local/share/nix" ]; # repl history
}
