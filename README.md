# Personal Nix Dotfiles

Maximum efficiency, minimum complexity development environment using Nix flakes.

**⚠️ Fork First**: This is my personal configuration.
Fork it and modify `modules/user.nix` and `modules/hosts/` before using.

## The Problem

Most development setups are chaotic: scattered config files, broken dependencies, "works on my machine" issues, hours spent on environment setup instead of actual work.

## Why Nix

**Reproducible** • **Declarative** • **Reliable**

One configuration that creates identical environments everywhere - from WSL to cloud servers to bare metal.

## Why This Configuration

Not just minimal - **strategically minimal**.
Every choice maximizes productivity while eliminating complexity:

**Complete Control**: Everything defined in code.
No hidden system state, no scattered dotfiles, no mysterious breakages.

**Zero Setup Friction**: Clone once, works everywhere.
Same keybindings, same tools, same workflow across all machines.

**Modern Toolchain**: Each tool chosen for proven superiority - `fd` over `find`, `rg` over `grep`, `eza` over `ls`.
Not trendy, just better.

**Smart Isolation**: Services in containers, projects in flakes.
No conflicts, no pollution, no "dependency hell."

**Try Anything**: `,` command lets you test tools instantly without installing.
Explore freely, commit nothing.

**Bulletproof Updates**: Atomic changes with instant rollbacks.
System updates cannot break your workflow.

**Intelligent Defaults**: Works immediately out of the box, yet infinitely customizable when needed.

## Usage

### For server

```bash
# Give the host its key before its first boot: see Secrets for adding a host
keys=$(mktemp -d)
chmod 755 "$keys" # its mode becomes the target's /
install -d -m 700 "$keys/persist/var/lib/sops-nix"
age-keygen -o "$keys/persist/var/lib/sops-nix/key.txt"

nix run github:nix-community/nixos-anywhere -- --flake ~/Projects/dotfiles#nazuna --target-host <user>@<host> --extra-files "$keys"
rm -r "$keys"

# On the server:
# Join the tailnet, then disable key expiry for it in the admin console
tailscale up
```

### For desktop (Secure Boot + TPM)

```bash
# Connect to WiFi (skip if using ethernet)
nmtui

# Partition disk (will prompt for LUKS encryption password)
nix-shell -p disko --run "sudo disko --mode destroy,format,mount --flake github:uigleki/dotfiles#akira"

# Give the host its key before its first boot: see Secrets for adding a host
sudo install -d -m 700 /mnt/persist/var/lib/sops-nix
nix-shell -p age --run age-keygen | sudo install -m 600 /dev/stdin /mnt/persist/var/lib/sops-nix/key.txt

# Install system
sudo nixos-install --no-root-passwd --flake github:uigleki/dotfiles#akira

# Reboot, enter BIOS, set Secure Boot to "Setup Mode", then boot
# Lanzaboote will auto-enroll Secure Boot keys and reboot

# Enroll TPM for automatic LUKS unlock
# Re-run after BIOS or Secure Boot (dbx) updates, which change the bound PCRs
sudo tpm-enroll

# Join the tailnet
tailscale up
```

### Secrets

Encrypted with [sops-nix](https://github.com/Mic92/sops-nix) in `secrets/`, to the keys in `.sops.yaml`: your SSH key, and each host's age key at `/persist/var/lib/sops-nix/key.txt`.
`sops` decrypts with `~/.ssh/id_ed25519`, asking for its passphrase.

- `sops secrets/common.yaml` — edit; `password` is the login password, from `mkpasswd`
- Adding a host: put the public key `age-keygen` printed into `.sops.yaml`, then `sops updatekeys secrets/*.yaml`, and commit before installing

A host without its key boots without a login password.

### For WSL

```bash
sudo nixos-rebuild switch --flake github:uigleki/dotfiles#inori
```

## Essential Workflow

### System Management

- `, <command>` — Try any tool without installing
- `u` — Rebuild and switch
- `uu` — Update flake inputs and rebuild
- `nh clean all --keep-one && nh os boot` — Clean old generations

### Core Tools

- `l` — List files with metadata (`eza`)
- `j <dir>` — Smart directory jump (`zoxide`)
- `fd` — Fast file search
- `rg` / `G` — Fast text search
- `f` — Editor (`helix`)
- `d` — File manager (`yazi`)
- `g` — Git interface (`lazygit`)

### Navigation Shortcuts

- **Ctrl-t** — File picker
- **Ctrl-r** — Command history
- **Alt-c** — Directory finder

## License

[AGPL-3.0](LICENSE)
