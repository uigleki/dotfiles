{
  homeManager.modules.base = {
    home.preservation."/persist".directories = [ ".local/share/direnv" ];

    programs = {
      direnv = {
        enable = true;
        nix-direnv.enable = true;
        silent = true;
      };

      # Its own .gitignore doesn't gray out the folder in editors
      git.ignores = [ ".rumdl_cache/" ];
    };
  };
}
