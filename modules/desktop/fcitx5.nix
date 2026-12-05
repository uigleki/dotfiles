{
  nixos.modules.desktop =
    { pkgs, ... }:
    {
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";

        fcitx5 = {
          addons = with pkgs; [
            fcitx5-mozc
            fcitx5-pinyin-moegirl
            fcitx5-pinyin-zhwiki
            qt6Packages.fcitx5-chinese-addons
          ];

          settings = {
            addons.pinyin.globalSection = {
              FirstRun = "False";
              ShuangpinProfile = "Xiaohe";
            };

            globalOptions = {
              Behavior.ShareInputState = "All";
              "Hotkey/TriggerKeys"."0" = "Super+space";
            };

            inputMethod = {
              "Groups/0" = {
                Name = "Default";
                "Default Layout" = "us";
              };

              "Groups/0/Items/0".Name = "keyboard-us";
              "Groups/0/Items/1".Name = "shuangpin";
              "Groups/0/Items/2".Name = "mozc";
            };
          };

          waylandFrontend = true;
        };
      };

      # dictionary data is CC BY-NC-SA
      nixpkgs.config.allowUnfreePackages = [ "fcitx5-pinyin-moegirl" ];
    };

  homeManager.modules.desktop.home.preservation."/persist".directories = [
    # learned conversions
    {
      directory = ".config/mozc";
      mode = "0700";
    }
    # learned pinyin and user dictionaries
    {
      directory = ".local/share/fcitx5";
      mode = "0700";
    }
  ];
}
