# Personal Nix Dotfiles

Maximum efficiency, minimum complexity development environment using Nix flakes.

**⚠️ Fork First**: This is my personal configuration.
Fork it and modify `modules/user.nix` and `modules/hosts/` before using.
Then replace the keys in `.sops.yaml` with your SSH key, and recreate `secrets/` with `sops`.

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

## Installation

The commands use my repository and host names, so replace them with your own.

### Server

```bash
keys=$(mktemp --directory)
chmod 755 "$keys" # its mode becomes the target's /
install --directory --mode=700 "$keys/persist/var/lib/sops-nix"
age-keygen --output "$keys/persist/var/lib/sops-nix/key.txt"

# Add the printed public key to .sops.yaml, then:
sops updatekeys secrets/common.yaml
sops secrets/nazuna.yaml # set healthcheck-url
git add .sops.yaml secrets && git commit --message "chore(secrets): add nazuna"

nix run github:nix-community/nixos-anywhere -- --flake ~/Projects/dotfiles#nazuna --target-host <user>@<host> --extra-files "$keys"
rm --recursive "$keys"

# On the server:
# Join the tailnet, then disable key expiry for it in the admin console
tailscale up
```

### Desktop (Secure Boot + TPM)

```bash
# Connect to WiFi (skip if using ethernet)
nmtui

# Partition disk (will prompt for LUKS encryption password)
nix-shell --packages disko --run "sudo disko --mode destroy,format,mount --flake github:uigleki/dotfiles#akira"

sudo install --directory --mode=700 /mnt/persist/var/lib/sops-nix
nix-shell --packages age --run age-keygen | sudo install --mode=600 /dev/stdin /mnt/persist/var/lib/sops-nix/key.txt

# On a machine with your SSH key: add the printed public key to .sops.yaml, then
#   sops updatekeys secrets/common.yaml && git commit --all --message "chore(secrets): add akira" && git push

# tarball-ttl 0: install the pushed commit, not the one Nix cached for disko
sudo nixos-install --no-root-passwd --option tarball-ttl 0 --flake github:uigleki/dotfiles#akira

# Reboot, enter BIOS, set Secure Boot to "Setup Mode", then boot
# Lanzaboote will auto-enroll Secure Boot keys and reboot

# Enroll TPM for automatic LUKS unlock
# Re-run after BIOS or Secure Boot (dbx) updates, which change the bound PCRs
sudo tpm-enroll

# Join the tailnet
tailscale up
```

### WSL

```bash
sudo nixos-rebuild switch --flake github:uigleki/dotfiles#inori
```

## Usage

Every host has the same commands.
`u` and `uu` rebuild from `~/Projects/dotfiles`, so clone your fork there first.

### System Management

- `, <command>` — Try any tool without installing
- `u` — Rebuild and switch
- `uu` — Update flake inputs and rebuild
- `nh clean all --keep-one && nh os boot` — Clean old generations
- `sops secrets/common.yaml` — Edit secrets; `password` is the login password, from `mkpasswd`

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
