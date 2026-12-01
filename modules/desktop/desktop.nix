{ config, ... }:
let
  nixos = config.nixos.modules;
in
{
  nixos.modules.desktop =
    { lib, pkgs, ... }:
    {
      imports = with nixos; [
        base
        hardening
        network
      ];

      environment.systemPackages = with pkgs; [
        libnotify
        wl-clipboard
      ];

      programs.appimage = {
        enable = true;
        binfmt = true;
      };

      # niri's module runs gnome-keyring; with this, passwd re-keys the login keyring too
      security.pam.services.passwd = {
        enableGnomeKeyring = true;
        # upstream makes unix "sufficient", which ends the stack before gnome_keyring runs
        rules.password.unix.control = lib.mkForce "required";
      };
    };

  homeManager.modules.desktop = {
    home.persistence = {
      "/cache".directories = [
        "Downloads"

        # launchers and icons that installers such as Steam and Wine write
        ".local/share/applications"
        ".local/share/icons"
        ".local/share/mime"
        ".local/share/vulkan"
      ];

      "/persist".directories = [
        ".config/dconf" # settings of GTK apps
        "Desktop"
        "Documents"
        {
          directory = ".local/share/keyrings";
          mode = "0700";
        }
        "Music"
        "Pictures"
        "Public"
        "Templates"
        "Videos"
      ];
    };

    xdg = {
      # defaults are declared in each app's module
      mimeApps.enable = true;
      terminal-exec.enable = true;
      # keeps the default English names under any login locale
      userDirs.enable = true;
    };
  };
}
