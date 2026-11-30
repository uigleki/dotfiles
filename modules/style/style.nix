{
  nixos.modules.desktop =
    { pkgs, ... }:
    {
      # GTK programs that nixpkgs does not wrap cannot load SVG icons without it
      programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];
    };

  homeManager.modules.desktop =
    { pkgs, ... }:
    let
      iconTheme = {
        name = "Papirus-Light";
        package = pkgs.papirus-icon-theme;
      };
    in
    {
      dconf.settings."org/gnome/desktop/interface".cursor-blink = false;

      gtk = {
        enable = true;
        inherit iconTheme;
      };

      home = {
        # file dialog history; Qt replaces it by rename, which a bind-mounted file refuses
        persistence."/persist".files = [
          {
            file = ".config/QtProject.conf";
            method = "symlink";
          }
        ];

        pointerCursor = {
          enable = true;
          name = "Bibata-Modern-Classic";
          package = pkgs.bibata-cursors;
          size = 24;
          gtk.enable = true;
        };
      };

      programs = {
        kitty.settings.cursor_blink_interval = 0;
        zed-editor.userSettings.cursor_blink = false;
      };

      qt = {
        enable = true;
        platformTheme.name = "qtct";

        qt6ctSettings = {
          Appearance.icon_theme = iconTheme.name;
          Interface.cursor_flash_time = 0;
        };
      };
    };
}
