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
    { lib, pkgs, ... }:
    {
      pre-commit.check.enable = false; # the hooks are for local commits, not for CI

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
      };
    };
}
