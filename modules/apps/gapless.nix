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
        configFile."rsgain/presets/streaming.ini".text = lib.generators.toINI { } {
          Global = {
            Album = false;
            ClipMode = "a";
            DualMono = true;
            ID3v2Version = 4;
            MaxPeakLevel = -1;
            TargetLoudness = -14; # as loud as YouTube and Spotify, which the music alternates with
            TruePeak = true;
          };
        };

        mimeApps.defaultApplicationPackages = [ pkgs.gapless ];
      };
    };
}
