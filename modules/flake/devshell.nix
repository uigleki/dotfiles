{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShell {
        inputsFrom = [ config.pre-commit.devShell ];

        packages = with pkgs; [
          # keep-sorted start
          age # age-keygen, for a new host's key
          deploy-rs
          mkpasswd # the hashed login password in secrets/common.yaml
          nixd
          sops
          # keep-sorted end
        ];

        shellHook = ''
          # git-hooks.nix sets core.hooksPath to .git/hooks, so linked worktrees skip every hook.
          # TODO: remove once nixpkgs has prek 0.6.1, which keeps its hooks in Git's config.
          git config --local --unset-all core.hooksPath || true
        '';
      };
    };
}
