{
  homeManager.modules.base =
    { config, ... }:
    let
      hook = "${config.programs.claude-code.configDir}/hooks/herdr-agent-state.sh";
    in
    {
      home = {
        # herdr reads its integration version from this path and asks to reinstall when it lags the binary;
        # its installer overwrites the path with a regular file
        file.${hook} = {
          source = "${config.programs.herdr.package}/share/herdr/integrations/claude/herdr-agent-state.sh";
          force = true;
        };

        persistence."/persist".directories = [
          ".config/herdr" # sessions and logs beside the declared config
          ".local/state/herdr"
        ];
      };

      programs = {
        # what `herdr integration install claude` would add
        claude-code.settings.hooks.SessionStart = [
          {
            hooks = [
              {
                type = "command";
                command = "bash '${hook}' session";
                timeout = 10;
              }
            ];
          }
        ];

        herdr = {
          enable = true;

          settings = {
            onboarding = false;
            theme.name = "catppuccin-latte";

            ui = {
              sidebar.agents.rows = [
                [
                  "state_icon"
                  "agent"
                  "workspace"
                ]
                [ "terminal_title_stripped" ]
              ];

              status_indicators = "symbols";
              toast.delivery = "terminal";
            };

            update.version_check = false;
          };
        };
      };
    };
}
