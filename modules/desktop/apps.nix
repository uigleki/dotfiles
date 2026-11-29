{
  homeManager.modules.desktop =
    { pkgs, ... }:
    {
      home = {
        packages = [ pkgs.freefilesync ];
        persistence."/persist".directories = [ ".config/FreeFileSync" ];
      };
    };
}
