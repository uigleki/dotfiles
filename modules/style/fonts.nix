{ lib, ... }:
let
  generics = region: rec {
    monospace = [
      "Ubuntu Sans Mono"
      "Noto Sans Mono CJK ${region}"
      "Symbols Nerd Font Mono"
    ];

    sans-serif = [
      "Ubuntu Sans"
      "Noto Sans CJK ${region}"
      "Symbols Nerd Font"
      "Noto Color Emoji"
    ];

    serif = sans-serif;
  };

  regions = {
    ja = "JP";
    ko = "KR";
    zh-hk = "HK";
    zh-tw = "TC";
  };

  rule = lang: generic: families: ''
    <match target="pattern">
      <test name="lang" compare="contains"><string>${lang}</string></test>
      <test name="family"><string>${generic}</string></test>
      <edit name="family" mode="prepend" binding="strong">
        ${lib.concatMapStrings (family: "<string>${family}</string>") families}
      </edit>
    </match>
  '';

  size = 11;
in
{
  nixos.modules.desktop =
    { lib, pkgs, ... }:
    {
      fonts = {
        fontconfig = {
          defaultFonts = with generics "SC"; {
            inherit monospace serif;
            sansSerif = sans-serif;
          };

          # fontconfig ranks family order above language, so SC's glyphs would render every CJK language; the regional font outranks SC only by binding strongly and running before the default-fonts alias.
          localConf = ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
            <fontconfig>
              ${lib.concatMapAttrsStringSep "" (
                lang: region: lib.concatMapAttrsStringSep "" (rule lang) (generics region)
              ) regions}
            </fontconfig>
          '';
        };

        packages = with pkgs; [
          nerd-fonts.symbols-only
          ubuntu-sans
          ubuntu-sans-mono
        ];
      };

      i18n.inputMethod.fcitx5.settings.addons.classicui.globalSection = {
        Font = "Sans Serif ${toString size}";
        MenuFont = "Sans Serif ${toString size}";
      };
    };

  # Generic names leave the family to fontconfig above; sizes follow GNOME's defaults.
  homeManager.modules.desktop =
    { osConfig, ... }:
    {
      dconf.settings."org/gnome/desktop/interface" = {
        document-font-name = "Sans Serif ${toString (size + 1)}";
        monospace-font-name = "Monospace ${toString size}";
      };

      # Games in the Steam Runtime bring their own /etc/fonts and read only the user's configuration.
      fonts.fontconfig = {
        inherit (osConfig.fonts.fontconfig) defaultFonts;

        configFile.regional = {
          priority = 51; # before home-manager's default-fonts alias at 52
          text = osConfig.fonts.fontconfig.localConf;
        };
      };

      gtk.font = {
        inherit size;
        name = "Sans Serif";
      };

      # qt6ct parses the quotes; unquoted, QSettings splits the value at the comma.
      qt.qt6ctSettings.Fonts = {
        fixed = ''"Monospace,${toString size}"'';
        general = ''"Sans Serif,${toString size}"'';
      };
    };
}
