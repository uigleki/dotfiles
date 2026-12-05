{ config, inputs, ... }:
{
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

        use-xdg-base-directories = true;
      };
    };

    nixpkgs.overlays = [
      # inheriting config shares the unfree allowlist with unstable
      (final: _: {
        unstable = import inputs.nixpkgs-unstable {
          inherit (final) config;
          inherit (final.stdenv.hostPlatform) system;
        };
      })
    ];

    programs.nix-ld.enable = true;
    system.stateVersion = config.user.stateVersion;
    systemd.tmpfiles.settings.remove-channels."/nix/var/nix/profiles/per-user/root/channels*".R = { };
  };

  # repl history
  homeManager.modules.base.home.preservation."/persist".directories = [ ".local/share/nix" ];
}
