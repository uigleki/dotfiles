{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  flake-file.inputs.git-hooks = {
    url = "github:cachix/git-hooks.nix";

    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-compat.follows = "";
    };
  };

  perSystem =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      devShells.default = pkgs.mkShell {
        inputsFrom = [ config.pre-commit.devShell ];

        packages = with pkgs; [
          deploy-rs
          nixd
        ];

        shellHook = ''
          # git-hooks.nix sets core.hooksPath to .git/hooks, so linked worktrees skip every hook
          git config --local --unset-all core.hooksPath || true
        '';
      };

      pre-commit.settings = {
        hooks = {
          # keep-sorted start block=yes
          actionlint.enable = true;
          betterleaks = {
            enable = true;
            package = pkgs.betterleaks;
            # scans the files it is given; the official `git --staged` would ignore them
            entry = "${lib.getExe pkgs.betterleaks} dir --redact --no-banner --verbose";
            types = [ "text" ];
          };
          deadnix.enable = true;
          keep-sorted.enable = true;
          nil = {
            enable = true;
            settings.denyWarnings = true;
          };
          nixfmt.enable = true;
          rumdl = {
            enable = true;
            args = [ "--fix" ];
          };
          statix.enable = true;
          tombi = {
            enable = true;
            package = pkgs.tombi;
            entry = "${lib.getExe pkgs.tombi} format --offline";
            files = "\\.toml$"; # not `types = [ "toml" ]`: some lock files are tagged toml too
          };
          typos.enable = true;
          yamlfmt = {
            enable = true;
            settings.lint-only = false;
          };
          # keep-sorted end
        };

        package = pkgs.prek;
      };
    };
}
