{ config, ... }:
let
  inherit (config) user;
in
{
  nixos.modules.base.programs.git.enable = true;

  homeManager.modules = {
    base = {
      # Recent repos, popups already seen
      home.preservation."/persist".directories = [
        {
          directory = ".local/state/lazygit";
          mode = "0700";
        }
      ];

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

        mergiraf = {
          enable = true;
          enableGitIntegration = true;
        };
      };
    };

    desktop =
      { config, lib, ... }:
      {
        programs.git = {
          settings.user = {
            name = user.gitName;
            email = user.gitEmail;
          };

          signing = {
            allowedSigners = lib.concatMapStrings (key: ''
              ${user.gitEmail} namespaces="git" ${key}
            '') user.sshKeys;

            format = "ssh";
            # The public key, so ssh-keygen signs through the agent holding the unlocked private key.
            key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
            signByDefault = true;
          };
        };
      };
  };
}
