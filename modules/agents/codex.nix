# installed outside Nix: curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh
{
  homeManager.modules.base =
    { config, pkgs, ... }:
    let
      inherit (config.home) homeDirectory;

      settings = {
        # retuned often
        model = "gpt-6-astra";
        model_reasoning_effort = "medium";

        analytics.enabled = false;

        features = {
          apps = false;
          memories = false;
        };

        feedback.enabled = false;
        include_collaboration_mode_instructions = false;
        model_auto_compact_token_limit = 300000;
        notice.hide_rate_limit_model_nudge = true;
        personality = "none";
        sandbox_mode = "workspace-write";
        sandbox_workspace_write.network_access = true;
        skills.bundled.enabled = false;

        tui = {
          auto_recap = false;
          show_tooltips = false;

          status_line = [
            "model-with-reasoning"
            "fast-mode"
            "context-used"
            "context-window-size"
            "five-hour-limit"
            "weekly-limit"
            "current-dir"
          ];
        };

        web_search = "live";
      };
    in
    {
      home = {
        packages = [ pkgs.bubblewrap ];

        persistence = {
          "/cache".directories = [ ".codex/packages" ];
          "/persist".directories = [ ".codex" ];
        };
      };

      # the same file holds project trust, so only the declared keys are enforced on it
      mutableSettings."${homeDirectory}/.codex/config.toml" = {
        format = "toml";
        mode = "0600";
        inherit settings;
      };
    };
}
