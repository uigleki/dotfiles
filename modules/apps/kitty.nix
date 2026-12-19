{
  nixos.modules.server =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.kitty.terminfo ]; # ssh from kitty keeps TERM=xterm-kitty
    };

  homeManager.modules.desktop = {
    programs.kitty = {
      enable = true;

      keybindings = {
        "ctrl+c" = "copy_or_interrupt";
        "ctrl+v" = "paste_from_clipboard";
      };

      settings = {
        # kitty finds the bold of Ubuntu Sans Mono 1.100 only through the family= form
        bold_font = "family=monospace";
        bold_italic_font = "family=monospace";

        copy_on_select = "yes";
        scrollback_lines = 10000;
        window_padding_width = 4;
      };
    };

    xdg.terminal-exec.settings.default = [ "kitty.desktop" ];
  };
}
