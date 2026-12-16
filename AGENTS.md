# AGENTS.md

A NixOS and home-manager configuration flake.

## Commands

- Verify an edit: `prek run --files <file>` — the same hooks the commit will run.
- Regenerate `flake.nix` after changing any `flake-file.inputs`: `nix run .#write-flake` — `flake.nix` is generated; `nix flake check` fails while it is stale.
- Eval a host without building it: `nix eval .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath`
  - Hosts importing `auto-upgrade` change drvPath on every edit, since it embeds the flake source.

## Git

- Make atomic commits as you go, without asking.
- After the whole task is committed, run `/code-review medium` once (never for docs or tests) and fix the real problems.

## Conventions

- Write comments, documentation, and commit messages in English.
- Only write a code comment to state a constraint the code itself can't show - never to say what the next line does, or why your change is correct; that's you talking to the reviewer, not the next reader.
- Don't use feature flags or backwards-compatibility shims when you can just change the code.
