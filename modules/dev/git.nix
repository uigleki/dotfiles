{ config, ... }:
let
  inherit (config) user;
in
{
  nixos.modules.base.programs.git.enable = true;

  homeManager.modules = {
    base = {
      home.persistence."/persist".directories = [ ".local/state/lazygit" ]; # recent repos, popups already seen

      programs = {
        delta = {
          enable = true;
          enableGitIntegration = true;
          options.navigate = true;
        };

        git = {
          enable = true;
          lfs.enable = true;

          settings = {
            branch.sort = "-committerdate";
            column.ui = "auto";
            commit.verbose = true;

            diff = {
              algorithm = "histogram";
              colorMoved = true;
            };

            fetch = {
              all = true;
              prune = true;
            };

            init.defaultBranch = "main";
            log.date = "iso";
            merge.conflictStyle = "zdiff3";
            pull.rebase = true;

            push = {
              autoSetupRemote = true;
              followTags = true;
            };

            rebase = {
              autoSquash = true;
              autoStash = true;
              updateRefs = true;
            };

            rerere.enabled = true;
            tag.sort = "version:refname";
          };
        };

        lazygit = {
          enable = true;
          settings.git.diffRenderers = [ { command = "delta --paging=never"; } ];
          shellWrapperName = "g";
        };
      };
    };

    desktop.programs.git.settings.user = {
      name = user.gitName;
      email = user.gitEmail;
    };
  };
}
