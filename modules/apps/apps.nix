{
  homeManager.modules.desktop =
    { pkgs, ... }:
    {
      dconf.settings."org/gnome/file-roller/dialogs/new" = {
        default-extension = ".7z";
        encrypt-header = true;
      };

      home = {
        packages = with pkgs; [
          # keep-sorted start
          _7zz # file-roller extracts encrypted 7z and zip with it
          file-roller
          freefilesync
          loupe
          papers
          unar # file-roller extracts encrypted rar with it
          # keep-sorted end
        ];

        preservation."/persist".directories = [ ".config/FreeFileSync" ];
      };

      xdg.mimeApps = {
        defaultApplicationPackages = [ pkgs.loupe ];
        defaultApplications."application/pdf" = "org.gnome.Papers.desktop";
      };
    };
}
