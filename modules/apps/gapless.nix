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
    let
      inherit (config.xdg.userDirs) music;
    in
    {
      dconf.settings."com/github/neithern/g4music" = {
        monitor-changes = true;
        music-dir = "file://${music}";
        play-background = true;
        replay-gain = lib.hm.gvariant.mkUint32 1; # track, not album: folders mix releases
        rotate-cover = false;
      };

      home = {
        file = lib.mapAttrs' (
          name: dir:
          lib.nameValuePair "${music}/${name}" {
            source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/${dir}";
          }
        ) user.musicDirs;

        packages = with pkgs; [
          gapless
          rsgain
        ];
      };

      xdg = {
        configFile."rsgain/presets/track.ini".text = lib.generators.toINI { } {
          Global = {
            Album = false;
            ClipMode = "n"; # players prevent clipping themselves, from the peak tag
            DualMono = true;
            ID3v2Version = 4;
            TargetLoudness = -18; # the ReplayGain 2.0 reference, which players assume
            TruePeak = true;
          };
        };

        mimeApps.defaultApplicationPackages = [ pkgs.gapless ];
      };
    };
}
