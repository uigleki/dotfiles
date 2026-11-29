{
  homeManager.modules.desktop =
    { pkgs, ... }:
    {
      dconf.settings."org/gnome/file-roller/dialogs/new".encrypt-header = true;

      home.packages = with pkgs; [
        _7zz # file-roller extracts encrypted 7z and zip with it
        file-roller
        unar # file-roller extracts encrypted rar with it
      ];
    };
}
