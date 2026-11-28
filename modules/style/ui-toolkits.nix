{
  homeManager.modules.desktop = {
    gtk.enable = true;

    # file dialog history; Qt replaces it by rename, which a bind-mounted file refuses
    home.persistence."/persist".files = [
      {
        file = ".config/QtProject.conf";
        method = "symlink";
      }
    ];

    qt = {
      enable = true;
      platformTheme.name = "qtct";
    };
  };
}
