{ config, ... }:
let
  inherit (config) user;
in
{
  nixos.modules.desktop =
    { pkgs, ... }:
    {
      # The audio thumbnailer calls ffmpegthumbnailer by name, which Nautilus's sandbox only resolves under /run/current-system.
      environment.systemPackages = [ pkgs.ffmpegthumbnailer ];

      services = {
        gnome.sushi.enable = true;
        gvfs.enable = true; # trash, removable drives and phones in Nautilus
      };
    };

  homeManager.modules.desktop =
    { config, pkgs, ... }:
    {
      dconf.settings = {
        "org/gnome/nautilus/preferences".default-folder-viewer = "list-view";
        # GTK4 and Nautilus already sort folders first; GTK3's dialog is the odd one out.
        "org/gtk/settings/file-chooser".sort-directories-first = true;
      };

      gtk.gtk3.bookmarks = map (dir: "file://${dir}") [
        config.xdg.userDirs.download
        "${config.xdg.userDirs.pictures}/Screenshots"
        "${config.home.homeDirectory}/${user.dirs.sync}"
      ];

      home = {
        packages = [ pkgs.nautilus ];

        preservation."/persist".directories = [
          {
            directory = ".local/share/gvfs-metadata";
            mode = "0700";
          }
        ];
      };

      xdg = {
        # Cryptomator's quick access replaces the link with a regular file.
        configFile."gtk-3.0/bookmarks".force = true;
        mimeApps.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";
      };
    };
}
