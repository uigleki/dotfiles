{ inputs, ... }:
{
  nixos.modules.base = {
    # the package picked when several provide a command
    preservation.preserveAt."/persist".users.root.directories = [ ".local/state/comma" ];

    # the channel tarball ships programs.sqlite, which turns this on; nix-index answers instead
    programs.command-not-found.enable = false;
  };

  homeManager.modules.base = {
    imports = [ inputs.nix-index-database.homeModules.nix-index ];
    # picks remembered per command
    home.preservation."/persist".directories = [ ".local/state/comma" ];

    programs.nix-index-database.comma.enable = true;
  };
}
