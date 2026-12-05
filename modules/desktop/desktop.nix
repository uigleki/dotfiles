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
    home.preservation = {
      "/cache".directories = [
        "Downloads"

        # launchers and icons that installers such as Steam and Wine write
        ".local/share/applications"
        ".local/share/icons"
        {
          directory = ".local/share/mime";
          mode = "0700";
        }
        ".local/share/vulkan"
      ];

      "/persist".directories = [
        # settings of GTK apps
        {
          directory = ".config/dconf";
          mode = "0700";
        }
        {
          directory = ".local/share/keyrings";
          mode = "0700";
        }
        "Desktop"
        "Documents"
        "Music"
        "Pictures"
        "Public"
        "Templates"
        "Videos"
      ];
    };

    xdg = {
      mimeApps.enable = true; # defaults are declared in each app's module
      terminal-exec.enable = true;
      userDirs.enable = true; # keeps the default English names under any login locale
    };
  };
}
