{
  homeManager.modules.base = {
    home.preservation."/persist".directories = [ ".local/share/direnv" ]; # the allowed .envrc hashes

    programs = {
      direnv = {
        enable = true;
        nix-direnv.enable = true;
        silent = true;
      };

      git.ignores = [
        ".direnv/"
        "/.pre-commit-config.yaml" # written by git-hooks.nix dev shells
        ".rumdl_cache/" # every dev shell runs rumdl
      ];
    };
  };
}
