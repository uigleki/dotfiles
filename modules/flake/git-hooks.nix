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
      devshell = {
        inputsFrom = [ config.pre-commit.devShell ];

        shellHook = ''
          # git-hooks.nix sets core.hooksPath to .git/hooks, so linked worktrees skip every hook.
          # TODO: remove once nixpkgs has prek 0.6.1, which keeps its hooks in Git's config.
          git config --local --unset-all core.hooksPath || true
        '';
      };

      pre-commit.settings = {
        excludes = [ "^secrets/" ]; # written by sops

        hooks = {
          # keep-sorted start block=yes
          actionlint.enable = true;
          betterleaks = {
            enable = true;
            package = pkgs.betterleaks;
            # Scans the files it is given; the official `git --staged` would ignore them.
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
            # Not `types = [ "toml" ]`: some lock files are tagged toml too.
            files = "\\.toml$";
          };
          typos.enable = true;
          yamlfmt = {
            enable = true;
            settings.lint-only = false;
          };
          zizmor = {
            enable = true;
            args = [ "--persona=pedantic" ];
          };
          # keep-sorted end
        };

        package = pkgs.prek;
      };
    };
}
