{
  homeManager.modules.desktop =
    { osConfig, ... }:
    let
      inherit (osConfig.fonts.fontconfig) defaultFonts;
    in
    {
      # downloads and workspace state; settings come from Nix
      home.preservation."/cache".directories = [ ".local/share/zed" ];

      programs.zed-editor = {
        enable = true;

        extensions = [
          # keep-sorted start
          "dart"
          "gdscript"
          "git-firefly"
          "html"
          "just"
          "nix"
          "toml"
          # keep-sorted end
        ];

        mutableUserKeymaps = false;
        mutableUserSettings = false;

        userKeymaps = [
          { bindings.ctrl-v = "editor::Paste"; }
          {
            context = "!Terminal";

            bindings.home = [
              "workspace::SendKeystrokes"
              "escape"
            ];
          }
          {
            context = "Editor";

            bindings = {
              ctrl-s = "workspace::Save";
              f6 = "editor::SortLinesCaseSensitive";
            };
          }
        ];

        userSettings = {
          collaboration_panel.dock = "left";

          git_panel = {
            dock = "left";
            tree_view = true;
          };

          outline_panel.dock = "left";
          project_panel.dock = "left";

          autosave = "on_focus_change";
          buffer_font_family = builtins.head defaultFonts.monospace;
          diagnostics.inline.enabled = true;
          diff_view_style = "unified";
          disable_ai = true;
          format_on_save = "on";
          helix_mode = true;
          relative_line_numbers = "enabled";
          semantic_tokens = "combined";
          sticky_scroll.enabled = true;
          tabs.git_status = true;

          telemetry = {
            diagnostics = false;
            metrics = false;
          };

          terminal.copy_on_select = true;
          ui_font_family = builtins.head defaultFonts.sansSerif;
          use_smartcase_search = true;

          wrap_guides = [
            80
            120
          ];
        };
      };

      xdg.mimeApps.defaultApplications."text/plain" = "dev.zed.Zed.desktop";
    };
}
