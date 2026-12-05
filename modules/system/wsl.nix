{ inputs, ... }:
{
  flake-file.inputs.nixos-wsl = {
    url = "github:nix-community/NixOS-WSL/main"; # TODO: move to release-26.11 once it is cut

    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-compat.follows = "";
    };
  };

  nixos.modules.wsl =
    { config, pkgs, ... }:
    {
      imports = [ inputs.nixos-wsl.nixosModules.default ];
      environment.systemPackages = [ pkgs.wget ];

      # NixOS-WSL creates its default user without a password, but grants it passwordless sudo and nix-daemon trust
      # only when the C sudo is in use
      nix.settings.trusted-users = [ config.user.username ];
      security.sudo-rs.wheelNeedsPassword = false;

      wsl = {
        enable = true;
        defaultUser = config.user.username;
      };
    };
}
