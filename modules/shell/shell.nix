{
  nixos.modules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # already in the closure, just not on PATH
        file
        jq
        python3
      ];
    };

  homeManager.modules.base = {
    home.preservation."/persist".directories = [ ".local/share/zoxide" ];

    programs = {
      bat.enable = true;
      bottom.enable = true;

      eza = {
        enable = true;

        extraOptions = [
          "--group-directories-first"
          "--time-style=iso"
        ];
      };

      fd.enable = true;

      ripgrep = {
        enable = true;
        arguments = [ "--smart-case" ];
      };

      yazi = {
        enable = true;
        shellWrapperName = "d";
      };

      zoxide = {
        enable = true;
        options = [ "--cmd j" ];
      };
    };
  };
}
