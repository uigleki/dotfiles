{ config, ... }:
let
  inherit (config) user;
in
{
  homeManager.modules.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      dconf.settings."com/github/neithern/g4music" = {
        music-dir = "file://${config.home.homeDirectory}/${user.dirs.music}";
        # track, not album: folders mix songs from different releases
        replay-gain = lib.hm.gvariant.mkUint32 1;
        rotate-cover = false;
      };

      home.packages = with pkgs; [
        gapless
        rsgain
      ];

      xdg.mimeApps.defaultApplicationPackages = [ pkgs.gapless ];
    };
}
