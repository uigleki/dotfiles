{ config, inputs, ... }:
{
  flake-file.inputs = {
    # Retuned often: release branch; keep in sync with home-manager's
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };

  nixos.modules.base = {
    nix = {
      buildLogRetention = "30d";
      channel.enable = false;

      settings = {
        auto-optimise-store = true;

        experimental-features = [
          "nix-command"
          "flakes"
        ];

        substituters = [ "https://${config.user.cachix.name}.cachix.org" ];
        trusted-public-keys = [ config.user.cachix.publicKey ];
        use-xdg-base-directories = true;
      };
    };

    nixpkgs.overlays = [
      # Inheriting config shares the unfree allowlist with unstable
      (final: _: {
        unstable = import inputs.nixpkgs-unstable {
          inherit (final) config;
          inherit (final.stdenv.hostPlatform) system;
        };
      })
    ];

    programs.nix-ld.enable = true;
    system.stateVersion = config.user.stateVersion;
  };

  # REPL history
  homeManager.modules.base.home.preservation."/persist".directories = [ ".local/share/nix" ];
}
