{
  homeManager.modules.base =
    { config, lib, ... }:
    {
      home = {
        preservation."/persist".directories = [
          ".config/fish" # universal variables
          ".local/share/fish"
        ];

        sessionVariables.COLORTERM = "truecolor"; # SSH drops it and Windows Terminal never sets it
      };

      programs = {
        bash = {
          enable = true;

          # Before bash-completion at 100, whose loading the exec would discard
          initExtra = lib.mkOrder 50 ''
            # Bash stays the login shell so that $SHELL stays POSIX: fish rejects the sh syntax that programs pass to $SHELL -c or send over SSH.
            if [[ $(< /proc/$PPID/comm) != "fish" && -z ''${BASH_EXECUTION_STRING} ]] 2> /dev/null; then
              shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
              exec ${lib.getExe config.programs.fish.package} $LOGIN_OPTION
            fi
          '';
        };

        fish = {
          enable = true;
          interactiveShellInit = "set fish_greeting";

          # Kept together because each name can have only one use
          shellAbbrs = {
            G = {
              expansion = "| rg";
              position = "anywhere";
            };

            c = "claude";
            co = "codex";
            f = "$EDITOR";
            gc = "git clone --depth=1";
            gl = "git pull";
            h = "herdr";
            k = "btm";
            l = "eza --long --all";
            u = "nh os switch";
            uu = "nh os switch --update";
          };
        };

        starship.enable = true;
      };
    };
}
