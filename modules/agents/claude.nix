# Installed outside Nix (package = null): curl -fsSL https://claude.ai/install.sh | bash
{
  homeManager.modules.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.programs.claude-code) configDir;

      jq = lib.getExe pkgs.jq;

      # prek needs .pre-commit-config.yaml in each worktree
      linkPreCommitConfig = {
        type = "command";

        command = ''
          main=''${PWD%%/.claude/worktrees/*}
          if [ "''${PWD%/*}" = "$main/.claude/worktrees" ] && [ -L "$main/.pre-commit-config.yaml" ] && [ ! -L .pre-commit-config.yaml ]; then
            ln --symbolic ../../../.pre-commit-config.yaml .
          fi
        '';
      };

      # Unset, Claude Code keeps .claude.json in ~, where a bind-mounted file would refuse its replace-by-rename.
      sessionVariables.CLAUDE_CONFIG_DIR = configDir;

      statuslineFilter = pkgs.writeTextFile {
        name = "claude-statusline.jq";
        text = builtins.readFile ./claude-statusline.jq;
        checkPhase = ''${jq} --null-input --from-file "$target"'';
      };
    in
    {
      home = {
        inherit sessionVariables;

        preservation = {
          "/cache".directories = [ ".local/share/claude" ];
          "/persist".directories = [ (lib.removePrefix "${config.home.homeDirectory}/" configDir) ];
        };
      };

      programs = {
        claude-code = {
          enable = true;
          package = null;

          context = ''
            # English practice

            I'm a Chinese speaker learning English, at CEFR B1. Reply to me in normal English.

            - Open your final reply with a recast of my message: how a fluent developer would have typed it.
            - Gloss words, idioms, and sentences above my level inline in Chinese: idempotent (幂等).
          '';

          # Cloud sessions read only the repo's .claude/settings.json; mirror behavior-changing keys there.
          settings = {
            # Retuned often; subagents get the model best at doing the work, since they otherwise inherit the session model, /model switches included.
            model = "opus";
            env.CLAUDE_CODE_SUBAGENT_MODEL = "opus";

            agentPushNotifEnabled = false;
            attribution = false;
            autoMemoryEnabled = false;
            awaySummaryEnabled = false;
            disableClaudeAiConnectors = true;
            disableWorkflows = true;

            env = {
              # keep-sorted start
              # Compacts at 300k (33k below the window): context rot degrades output long before 1M.
              CLAUDE_CODE_AUTO_COMPACT_WINDOW = 333000;
              CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = 1;
              CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS = 5;
              CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH = 1;
              CLAUDE_CODE_MAX_WEB_SEARCHES_PER_SESSION = 1000;
              CLAUDE_CODE_RETRY_WATCHDOG = 1;
              DISABLE_ERROR_REPORTING = 1;
              DISABLE_FEEDBACK_COMMAND = 1;
              PREK_QUIET = 1;
              # keep-sorted end
            };

            hooks = {
              SessionStart = [
                {
                  hooks = [
                    linkPreCommitConfig
                    {
                      type = "command";
                      # A Claude worktree's .envrc starts blocked
                      command = ''cd "''${CLAUDE_PROJECT_DIR%%/.claude/worktrees/*}" && direnv export bash > "$CLAUDE_ENV_FILE"'';
                    }
                  ];
                }
              ];

              PostToolUse = [
                {
                  matcher = "EnterWorktree";
                  hooks = [ linkPreCommitConfig ];
                }
              ];

              SubagentStart = [ { hooks = [ linkPreCommitConfig ]; } ];
            };

            inputNeededNotifEnabled = true;

            permissions = {
              # Only claude --print needs this: interactive sessions already default to auto.
              defaultMode = "auto";

              deny = [
                # keep-sorted start
                # Denied rather than enableArtifact = false, which also drops the session scratchpad.
                "Artifact"
                # Mid-turn questions either stall unattended runs or time out into a guess.
                "AskUserQuestion"
                # Auto mode replaces the plan-then-approve loop
                "EnterPlanMode"
                "ExitPlanMode"
                # Makes /code-review fork a fresh reviewer even when driven from the app or claude.ai.
                "ReportFindings"
                # keep-sorted end
              ];
            };

            promptSuggestionEnabled = false;
            remoteControlAtStartup = true;
            skipDangerousModePermissionPrompt = true;
            spinnerTipsEnabled = false;

            statusLine = {
              type = "command";
              command = "${jq} --raw-output --from-file ${statuslineFilter}";
            };

            syncClaudeAiSkills = false;
            theme = "auto";
            tui = "fullscreen";
          };
        };

        git.ignores = [
          "**/.claude/settings.local.json" # Claude Code adds it on first writing the file
          "**/.claude/worktrees/" # Claude Code adds it only once a scheduled task runs
        ];
      };

      systemd.user = { inherit sessionVariables; };
    };
}
