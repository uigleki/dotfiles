{ inputs, ... }:
let
  theme = "Catppuccin Latte";

  zedTheme = {
    light = theme;
    dark = "Catppuccin Macchiato";
  };
in
{
  flake-file.inputs = {
    catppuccin-bottom = {
      url = "github:catppuccin/bottom";
      flake = false;
    };

    catppuccin-lazygit = {
      url = "github:catppuccin/lazygit";
      flake = false;
    };

    catppuccin-mpv = {
      url = "github:catppuccin/mpv";
      flake = false;
    };

    catppuccin-starship = {
      url = "github:catppuccin/starship";
      flake = false;
    };

    eza-themes = {
      url = "github:eza-community/eza-themes";
      flake = false;
    };

    yazi-flavors = {
      url = "github:yazi-rs/flavors";
      flake = false;
    };
  };

  homeManager.modules.desktop.programs.noctalia.settings.theme = {
    builtin = "Catppuccin";
    mode = "light";
  };

  homeManager.modules.base =
    { config, lib, ... }:
    {
      home.sessionVariables.LG_CONFIG_FILE = lib.concatStringsSep "," [
        "${config.xdg.configHome}/lazygit/config.yml"
        "${inputs.catppuccin-lazygit}/themes-mergable/latte/mauve.yml"
      ];

      programs = {
        bat.config.theme = theme; # bat --list-themes
        bottom.settings = lib.importTOML "${inputs.catppuccin-bottom}/themes/latte.toml";
        delta.options.syntax-theme = theme;
        # Every catppuccin theme bundled with fish uses Latte for light mode.
        fish.interactiveShellInit = "fish_config theme choose catppuccin-mocha --color-theme=light";

        # https://github.com/catppuccin/fzf/blob/main/themes/catppuccin-fzf-latte.sh
        fzf.colors = {
          bg = "#EFF1F5";
          "bg+" = "#CCD0DA";
          border = "#9CA0B0";
          fg = "#4C4F69";
          "fg+" = "#4C4F69";
          header = "#D20F39";
          hl = "#D20F39";
          "hl+" = "#D20F39";
          info = "#8839EF";
          label = "#4C4F69";
          marker = "#7287FD";
          pointer = "#DC8A78";
          prompt = "#8839EF";
          selected-bg = "#BCC0CC";
          spinner = "#DC8A78";
        };

        helix.settings.theme = "catppuccin_latte"; # :theme
        herdr.settings.theme.name = "catppuccin-latte";
        kitty.themeFile = "Catppuccin-Latte"; # kitty +kitten themes
        mpv.config.include = "${inputs.catppuccin-mpv}/themes/latte/mauve.conf";

        starship.settings = {
          palette = "catppuccin_latte";
        }
        // lib.importTOML "${inputs.catppuccin-starship}/themes/latte.toml";

        yazi = {
          flavors.catppuccin-latte = "${inputs.yazi-flavors}/catppuccin-latte.yazi";

          theme.flavor = {
            dark = "catppuccin-latte";
            light = "catppuccin-latte";
          };
        };

        zed-editor = {
          extensions = [
            "catppuccin"
            "catppuccin-icons"
          ];

          userSettings = {
            icon_theme = zedTheme;
            theme = zedTheme;
          };
        };
      };

      xdg.configFile."eza/theme.yml".source = "${inputs.eza-themes}/themes/catppuccin-latte.yml";
    };
}
