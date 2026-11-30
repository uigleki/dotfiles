let
  cursor = pkgs: {
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
  };
in
{
  nixos.modules.desktop =
    { pkgs, ... }:
    let
      pointerCursor = cursor pkgs;
    in
    {
      services.displayManager.noctalia-greeter = {
        cursorTheme = { inherit (pointerCursor) name package; };
        settings.cursor = { inherit (pointerCursor) size; };
      };
    };

  homeManager.modules.desktop =
    { config, pkgs, ... }:
    {
      home.pointerCursor = cursor pkgs // {
        enable = true;
        gtk.enable = true;
      };

      wayland.windowManager.niri.settings.cursor = {
        xcursor-size = config.home.pointerCursor.size;
        xcursor-theme = config.home.pointerCursor.name;
      };
    };
}
