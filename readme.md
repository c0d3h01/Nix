# Nix

[![CI](https://github.com/c0d3h01/Nix/actions/workflows/ci.yaml/badge.svg)](https://github.com/c0d3h01/Nix/actions/workflows/ci.yaml)
[![NixOS unstable](https://img.shields.io/badge/NixOS-unstable-5277C3?logo=nixos&logoColor=white)](https://nixos.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

My personal NixOS + Home Manager configuration, as a single flake. It drives an
AMD laptop as a GNOME development workstation: Btrfs on NVMe, PipeWire,
Podman and libvirt, Ollama for local LLMs, and a terminal setup built around
zsh, tmux and Neovim (nixvim).

Feel free to borrow modules. Each file does one thing, so most of them can be
copied into another config on their own.

---

## Contents

- [Highlights](#highlights)
- [Repository layout](#repository-layout)
- [What's inside](#whats-inside)
- [Installation](#installation)
- [Day-to-day usage](#day-to-day-usage)
- [Using this config yourself](#using-this-config-yourself)
- [Secrets](#secrets)
- [CI](#ci)
- [Notes and caveats](#notes-and-caveats)

---

## Highlights

- **One flake, two outputs**: `nixosConfigurations.nixos` for the system
  (with Home Manager as a NixOS module), plus a standalone
  `homeConfigurations.nixos` for non-NixOS machines.
- **Small, single-purpose modules**: one concern per file, grouped into
  `hardware`, `kernel`, `network`, `services` and `system`.
- **Desktop toggle**: GNOME (default) or KDE Plasma 6, switched with one
  boolean.
- **Btrfs layout** with `@`, `@home`, `@nix` and `@var` subvolumes, weekly
  scrub and TRIM, an 8 GiB swapfile and zswap (lz4).
- **Memory pressure handling** with earlyoom, tuned to kill browsers and
  build tools first and keep the desktop session alive.
- **Self-maintaining Nix store**: weekly GC (older than 30 days), store
  optimisation and stale gcroot cleanup.
- **Encrypted secrets** with [sops-nix](https://github.com/Mic92/sops-nix)
  and age.
- **Linted and evaluated on every push**: alejandra, statix, deadnix,
  shellcheck and a full evaluation of both configurations.

## Repository layout

```text
.
├── flake.nix                 # inputs, nixosConfigurations, homeConfigurations, devShell
├── flake.lock
├── Makefile                  # rebuild / home / install / lint shortcuts
├── nixos-setup.sh            # partition + install / rescue script
├── secrets/default.yaml      # sops-encrypted secrets
├── .sops.yaml                # age recipients
└── modules
    ├── nixos                 # system configuration
    │   ├── hardware          # AMD GPU/CPU, bootloader, firmware, power, swap, input
    │   ├── kernel            # kernel version, boot params, sysctl, hardening, polkit
    │   ├── network           # NetworkManager + networkd, firewalld/nftables, DNS, GnuPG
    │   ├── services          # Podman, libvirt, Ollama, Wireshark
    │   └── system            # desktop, audio, fonts, users, Nix daemon, packages, ...
    └── home                  # Home Manager (user c0d3h01)
        ├── zsh, bash, starship, tmux, nixvim, ...
        └── git, gh, delta, lazygit, direnv, ...
```

Every directory has a `default.nix` that imports its files. To turn a module
off, comment out its line there.

## What's inside

### System

| Area | Details |
|---|---|
| **Channel** | `nixos-unstable` |
| **Kernel** | `linuxPackages_6_12`, quiet boot, zswap, custom sysctl and sysfs tuning |
| **Boot** | GRUB (EFI), 20 generations kept |
| **Filesystem** | Btrfs subvolumes (`@`, `@home`, `@nix`, `@var`), `noatime`, weekly scrub + fstrim |
| **GPU / CPU** | AMD: `amdgpu` loaded in initrd, VA-API/VDPAU, microcode updates |
| **Desktop** | GNOME on Wayland (GDM), with indexing, online accounts and GNOME Software trimmed out. Plasma 6 available behind a toggle |
| **Audio** | PipeWire (ALSA, PulseAudio, JACK) + WirePlumber, Bluetooth |
| **Networking** | NetworkManager on systemd-networkd, systemd-resolved, Cloudflare/Google DNS, randomised Wi-Fi MAC |
| **Firewall** | firewalld (nftables backend, lockdown on) |
| **Memory** | earlyoom with avoid/prefer lists, zswap, 8 GiB swapfile |
| **Fonts** | Noto (incl. CJK and emoji), JetBrainsMono Nerd Font, MS core fonts |
| **Compatibility** | nix-ld (with graphics libs), AppImage binfmt, Flatpak, distrobox |
| **Locale** | `en_US.UTF-8` with `en_IN` regional formats, `Asia/Kolkata`, Caps Lock → Escape |

### Services

| Service | Notes |
|---|---|
| **Podman** | Docker-compatible CLI, `podman-compose`, `docker-buildx`, `kubectl` |
| **libvirt / QEMU-KVM** | with virt-manager |
| **Ollama** | local LLM runtime |
| **Wireshark** | with USB capture (`usbmon`) |
| **OpenSSH** | hardened, key-only (module included but off by default, see `network/default.nix`) |

### Development tooling (system-wide)

VS Code (FHS), GitHub Desktop, Go + gopls, Rust (cargo, rustc, rustfmt,
rust-analyzer), GCC, Python 3.13 + JupyterLab, Ruby, OCaml + opam,
TeX Live (basic), nil/nixd, LibreOffice and qBittorrent.

### Home Manager

| Category | Programs |
|---|---|
| **Shell** | zsh (autosuggestions, syntax highlighting), bash, starship prompt, nix-your-shell |
| **Terminal workflow** | tmux (prefix `C-a`), fzf, zoxide, eza, bat, fd, ripgrep, htop, dircolors |
| **Editor** | Neovim via [nixvim]: Gruvbox, neo-tree, lualine, treesitter, LSP (gopls, nil, lua_ls, bashls, taplo), rustaceanvim, autopairs |
| **Git** | git, delta, lazygit, gh |
| **Dev env** | direnv + nix-direnv |
| **Apps** | Spotify via [spicetify], Vesktop (Discord), yt-dlp |
| **Available, disabled** | kitty, ghostty, GTK theming |

[nixvim]: https://github.com/nix-community/nixvim
[spicetify]: https://github.com/Gerg-L/spicetify-nix

### Flake inputs

| Input | Purpose |
|---|---|
| [nixpkgs](https://github.com/NixOS/nixpkgs) | `nixos-unstable` |
| [home-manager](https://github.com/nix-community/home-manager) | user environment |
| [sops-nix](https://github.com/Mic92/sops-nix) | secrets |
| [nixvim](https://github.com/nix-community/nixvim) | Neovim configured in Nix |
| [spicetify-nix](https://github.com/Gerg-L/spicetify-nix) | themed Spotify |
| [flake-utils](https://github.com/numtide/flake-utils) | per-system devShell and formatter |

## Installation

> [!WARNING]
> `nixos-setup.sh install` **wipes the target disk**. It refuses to touch the
> disk you booted from and asks you to type `yes` first, but check the device
> name carefully.

From a NixOS live ISO:

```bash
nix-shell -p git gnumake
git clone https://github.com/c0d3h01/Nix && cd Nix

# Partition (512 MiB ESP + Btrfs), create subvolumes and swapfile, then install
make install DISK=/dev/nvme0n1
```

The script creates the partition labels (`NIX-BOOT`, `nix-root`), subvolumes
and swapfile that `modules/nixos/system/filesystem.nix` expects, then runs
`nixos-install --flake .#nixos`.

To repair an existing install later, mount it and chroot in:

```bash
make rescue DISK=/dev/nvme0n1
```

If you partition by hand, use the same labels and subvolume names, then run
`make install-nixos`.

## Day-to-day usage

| Command | What it does |
|---|---|
| `make rebuild` | `nixos-rebuild switch --flake .#nixos` |
| `make home` | standalone Home Manager switch (non-NixOS) |
| `make check` | `nix flake check --all-systems` |
| `make lint` | alejandra, statix and deadnix checks |
| `make fmt` | format all Nix files with alejandra |
| `make clean` | garbage-collect and optimise the store |
| `nix flake update` | bump all inputs |
| `nix develop` | shell with nil, sops, age, alejandra, statix, deadnix, nom, home-manager |

`.envrc` loads the dev shell automatically if you use direnv.

## Using this config yourself

This is a personal config, so a few things are hard-coded to me and my
hardware. Change these before you build it:

1. **Users and passwords**: `modules/nixos/system/users.nix` defines
   `c0d3h01` and `anon` with hashed passwords and my SSH key. Replace them;
   generate a hash with `mkpasswd -m yescrypt`.
2. **Home Manager user**: `modules/home/home.nix` (username and home
   directory) and `users.c0d3h01` in `flake.nix`.
3. **Git identity**: `modules/home/git.nix`.
4. **Hostname, timezone, locale**: top of `users.nix`.
5. **Hardware**: `modules/nixos/hardware/amd.nix` assumes an AMD GPU/CPU,
   and `hardware.nix` lists initrd modules for NVMe/AHCI/USB. Compare with
   the output of `nixos-generate-config`.
6. **Filesystems**: `modules/nixos/system/filesystem.nix` mounts by label.
   Keep the labels or change them to match your disk.
7. **Secrets**: replace the age key in `.sops.yaml` with your own and
   re-create `secrets/default.yaml` (see below), or remove the two
   `secrets.nix` modules.
8. **Desktop**: switch with these two lines in
   `modules/nixos/system/default.nix`:

   ```nix
   services.gnomeDesktop.enable = true;
   services.kdeDesktop.enable = false;
   ```

To use a single module elsewhere, copy the file and import it. Most modules
take only `pkgs`/`lib` and have no dependencies on the rest of the repo.

## Secrets

Secrets live in `secrets/default.yaml`, encrypted with
[sops](https://github.com/getsops/sops) for the age recipient in `.sops.yaml`.

- **System**: sops-nix decrypts with the host's SSH key
  (`/etc/ssh/ssh_host_ed25519_key`).
- **Home Manager**: decrypts with `~/.ssh/id_ed25519`.

```bash
nix develop                    # provides sops and age
sops secrets/default.yaml      # edit in place
```

To use your own key, put your age public key in `.sops.yaml` (an SSH key can
be converted with `ssh-to-age`) and run `sops updatekeys secrets/default.yaml`.

## CI

[`.github/workflows/ci.yaml`](.github/workflows/ci.yaml) runs on every push
and pull request:

- **flake-checker**: `flake.lock` health (nixpkgs must be less than 30 days old)
- **lint**: alejandra, statix, deadnix, shellcheck
- **eval**: evaluates the NixOS and Home Manager configurations, so removed or
  renamed options fail in CI instead of at `nixos-rebuild`

## Notes and caveats

- **`mitigations=off`** is set in `modules/nixos/kernel/params.nix` for
  performance. It disables CPU vulnerability mitigations; remove it if that
  trade-off isn't right for you.
- **`system.stateVersion`** follows the current NixOS release
  (`config.system.nixos.release`) instead of being pinned to the install
  release. If you copy this config, pin it to the release you install, e.g.
  `"26.05"`.
- **Documentation is disabled** (`man`, `info`, NixOS manual) to save closure
  size. Re-enable it in `modules/nixos/system/documentation.nix`.
- **Firewall** opens 22, 80, 443, 8080 and 59010-59011. Trim the list in
  `modules/nixos/network/firewalld.nix`.

## License

[MIT](LICENSE) © Harshal Sawant
