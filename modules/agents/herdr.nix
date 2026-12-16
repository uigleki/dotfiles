{
  homeManager.modules.base =
    { config, pkgs, ... }:
    let
      integration = agent: {
        source = "${config.programs.herdr.package}/share/herdr/integrations/${agent}/herdr-agent-state.sh";
        force = true;
      };

      claudeHook = "${config.programs.claude-code.configDir}/hooks/herdr-agent-state.sh";
      codexHook = "${config.home.homeDirectory}/.codex/herdr-agent-state.sh";

      sessionStart = hook: [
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
    in
    {
      home = {
        # herdr reads its integration versions from these paths and asks to reinstall when they lag the binary;
        # its installer overwrites the paths with regular files
        file = {
          ${claudeHook} = integration "claude";
          ${codexHook} = integration "codex";
        };

        preservation."/persist".directories = [
          ".config/herdr" # sessions and logs beside the declared config
          ".local/state/herdr"
        ];
      };

      programs = {
        # what `herdr integration install claude` and `herdr integration install codex` would add
        claude-code.settings.hooks.SessionStart = sessionStart claudeHook;

        codex = {
          hooks.SessionStart = sessionStart codexHook;
          settings.features.hooks = true;
        };

        herdr = {
          enable = true;
          package = pkgs.unstable.herdr;

          settings = {
            onboarding = false;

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
