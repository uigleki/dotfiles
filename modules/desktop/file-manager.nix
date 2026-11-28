{
  nixos.modules.desktop =
    { pkgs, ... }:
    {
      # the audio thumbnailer calls ffmpegthumbnailer by name, which Nautilus's sandbox only resolves under /run/current-system
      environment.systemPackages = [ pkgs.ffmpegthumbnailer ];
      services.gvfs.enable = true; # trash, removable drives and phones in Nautilus
    };

  homeManager.modules.desktop =
    { pkgs, ... }:
    {
      home = {
        packages = [ pkgs.nautilus ];

        persistence."/persist".directories = [
          ".local/share/gvfs-metadata" # per-file metadata, e.g. custom icons
          ".local/share/nautilus" # starred files and scripts
        ];
      };

      xdg.mimeApps.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";
    };
}
