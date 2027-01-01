# dotfiles

CachyOS dotfiles, managed with [mise bootstrap](https://mise.jdx.dev/bootstrap.html): system packages,
system files, services, dotfiles, tools and setup hooks for three kinds of machine.

| Machine | Environment set | What it gets |
|---|---|---|
| Desktop (real machine) | `desktop` = `desktop` + `virt` | everything, including libvirt/QEMU |
| Test VM | `vm` = `desktop` + `vm` | the same desktop, without virtualization (can be turned on, see [Virtualization](#virtualization)) |
| WSL (Arch, CLI only) | `wsl` | the command-line modules only |

Changes are tested in the VM first, then applied on the real machine.

---

## New machine

Bootstrap clones this repo over SSH, so the SSH key has to exist and be on GitHub first.

```fish
# 1. the minimum to get started
sudo pacman -S --needed git mise openssh

# 2. SSH key (ECDSA P-384, with a passphrase); same command as `mise run keys`
ssh-keygen -t ecdsa -b 384 -a 100 -f ~/.ssh/id_ecdsa -C "$USER@$(hostname)"
cat ~/.ssh/id_ecdsa.pub
```

3. Add the public key on GitHub twice: as an **authentication key** and as a **signing key**
   (Settings → SSH and GPG keys).

```fish
# 4. check what bootstrap would do (use -E vm or -E wsl on those machines)
mise -E desktop bootstrap \
        --from 'git@github.com:amreshh/dotfiles.git?ref=mise' \
        --from-dir ~/.dotfiles \
        --config-dir mise/.config/mise \
        --save-env --dry-run

# 5. apply it (sudo -v caches your password for the hooks that need root)
sudo -v; mise -E desktop bootstrap \
        --from 'git@github.com:amreshh/dotfiles.git?ref=mise' \
        --from-dir ~/.dotfiles \
        --config-dir mise/.config/mise \
        --save-env
```

`--save-env` writes the environment to `~/.config/mise/miserc.local.toml`, so later runs are just `mise bootstrap`.

6. Finish up:
   - **Log out and back in:** fish becomes the login shell, greetd + the Noctalia greeter start niri,
     and PAM unlocks the gnome-keyring.
   - **Desktop only:** `sudo usermod -aG libvirt $USER`, then log in again (`setup:virt` reminds you).
   - **Flatpak bundles installed earlier by hand** (not from a remote) have to be removed once; see [Flatpak](#flatpak).

---

## Day to day

```fish
mise bootstrap              # apply everything; run from ~, not from inside ~/.dotfiles
mise bootstrap --dry-run    # show what would change
mise bootstrap --only dotfiles
mise config ls              # which config files / modules are loaded
mise tasks                  # all tasks
mise run setup:<module>     # run one module's hook on its own
```

- Run bootstrap from `~`. Inside `~/.dotfiles`, mise also reads the same files a second time as a project config.
- Bootstrap installs what's missing and keeps files and services in line; it doesn't update packages.
  Update the system as usual.
- Before a run that you know changes system settings (fstab, locales): `sudo -v; mise bootstrap`.

### Bootstrap output

- `task.quiet = true` in `config.toml` hides mise's own lines (command echo, timings) for every task.
- Chatty hooks (fish, yazi, bat, nvim) are silent unless `HOOKS_VERBOSE` is set. Failures always print a ✘ line.

| | |
|---|---|
| One verbose run | `HOOKS_VERBOSE=1 mise bootstrap` (or `HOOKS_VERBOSE=1 mise run setup:<module>`) |
| Verbose from now on | `set -Ux HOOKS_VERBOSE 1` |
| Back to quiet | `set -e HOOKS_VERBOSE` |

In fish, `set` without `-x` is not exported, so mise doesn't see it.

- Hooks that need root use `sudo -n`. When sudo has no cached password, they make no changes and print a ⚠ line
  with the command to run by hand, so bootstrap never waits on a hidden password prompt.

### Manual tasks

Bootstrap only runs the `setup:*` hooks. These are run by hand:

| Task | What it does | When |
|---|---|---|
| `mise run keys` | Creates `~/.ssh/id_ecdsa` (ECDSA P-384, asks for a passphrase) if it doesn't exist | Once per new machine |
| `mise run bat:update-theme` | Downloads the latest TokyoNight Storm theme for bat into the repo and rebuilds bat's cache | When you want a newer theme; review the diff, then commit |
| `mise run git:update-delta-theme` | Downloads the latest TokyoNight Storm colors for delta into the repo | When you want newer colors; review the diff, then commit |

The theme tasks change files in `~/.dotfiles`; other machines get the result through git and the dotfile links.

---

## How it's organized

```
~/.dotfiles/
├── mise/.config/mise/
│   ├── miserc.toml            # environment sets (desktop, vm, wsl)
│   ├── config.toml            # bootstrap task, settings, the `mise` dotfile group
│   └── conf.d/<module>/
│       ├── mise.toml          # loads on every machine
│       ├── mise.desktop.toml  # loads where `desktop` is active (desktop + VM)
│       ├── mise.wsl.toml      # loads on WSL
│       └── mise.virt.toml     # loads where `virt` is active
└── <app>/                     # dotfiles, laid out like $HOME (stow style)
    └── .config/<app>/…
```

- **One module per app.** A module installs the packages, links the app's dotfiles (`[dotfile_groups] <app> = {}`),
  manages system files and services, and optionally defines a `setup:<module>` hook.
- **Hooks:** `[tasks.bootstrap]` depends on `setup:*`, so every hook that exists on a machine runs automatically.
  A module that doesn't load on a machine simply has no hook there; no placeholders are needed.
- **Linking:** the `mise` dotfile group in `config.toml` links every file under `mise/.config/mise/`
  (including each module) into `~/.config/mise/`. New modules are linked on the next bootstrap.
- **Templates:** files ending in `.tera` are rendered per machine (`mode = "template"`), for example
  `niri/outputs.kdl.tera` (VM vs. desktop monitor) and `pinentry/preexec.tera` (pinentry per machine).

### Adding a module

1. Create `mise/.config/mise/conf.d/<module>/mise.toml` (or `mise.desktop.toml` etc.).
2. Put the app's dotfiles in `~/.dotfiles/<app>/`, laid out like `$HOME`, and add `[dotfile_groups] <app> = {}`.
3. Optional: a `[tasks."setup:<module>"]` hook. Keep it safe to repeat, quiet when nothing changes,
   and use `sudo -n` if it needs root.
4. `mise bootstrap --dry-run`, then `mise bootstrap`.

### Removing a module or config file

mise doesn't uninstall anything that you remove from the config (packages, flatpaks, services stay as they are).
Remove those by hand, then clean up links that now point nowhere:

```fish
find ~/.config/mise -xtype l -print -delete
```

---

## Modules

| Module | Machines | Contents |
|---|---|---|
| azure | all | azure-cli (pipx tool), `~/.azure/config` |
| bat | all | bat, TokyoNight Storm theme |
| btrfs | desktop, VM | btrfs-assistant, snapper support, recovery, zstd:4 compression, snapper cleanup timer |
| common | all | fonts, CLI tools (eza, fd, fzf, ripgrep, gopass, age, podman, uv, …), `~/.ignore` |
| fish | all | fish (login shell), fisher plugins, prompt |
| flatpak | desktop, VM | flatpak, user remotes, Storyteller apps |
| ghostty | desktop, VM | ghostty |
| git | all | git, delta (TokyoNight), SSH commit signing |
| helium | desktop, VM | Helium browser, desktop entry with the keyring flag |
| keyring | desktop, VM | gnome-keyring, unlocked at login through PAM |
| kube | desktop, VM | kubectl, talosctl, fluxcd |
| locale | all | en_US language and dates, nl_NL formats |
| niri | desktop, VM | niri, outputs per machine |
| noctalia | desktop, VM | Noctalia shell, greetd + Noctalia greeter |
| nvim | all | Neovim + LazyVim, tree-sitter, node |
| opencode | all | opencode (mise tool) |
| pinentry | all | pinentry: qt on desktop/VM, gtk on WSL, curses over SSH |
| ssh | all | OpenSSH, ssh-agent, PQ-only config, `allowed_signers` |
| strata | desktop, VM | Strata file manager (mise tool) and its runtime dependencies |
| ufw | desktop, VM | ufw, enabled at boot |
| virt | desktop (`virt`) | QEMU, virt-manager, swtpm, libvirt |
| yazi | all | yazi, preview tools, git plugin |

### SSH and signing

- Key: `~/.ssh/id_ecdsa` (ECDSA P-384, passphrase, `-a 100`). Private keys never go into the repo.
- Key exchange is post-quantum only (`mlkem768x25519-sha256`, `sntrup761x25519-sha512`), with no silent fallback.
  A host that can't do that gets its own block in `~/.ssh/conf.d/` (for example Azure DevOps).
- Commits and tags are signed with the same key (`gpg.format = ssh`).
- `setup:ssh` generates `~/.ssh/allowed_signers` from the local public key, so `git log --show-signature`
  works without committing the key. Each machine only verifies its own commits locally; GitHub verifies all of them.

### Locale

- English language and dates (`LANG`, `LC_TIME` = en_US), Dutch formats for numbers, money, units, paper,
  addresses and phone numbers (nl_NL).
- `/etc/locale.gen` lists only the locales used; `setup:locale` generates any that are missing.
- Changes take effect at the next login.

### Btrfs / snapper

- `setup:btrfs` sets `compress=zstd:4` in `/etc/fstab` (only where `compress=zstd` has no level), verifies fstab
  (restores a backup if that fails), reloads systemd, and remounts `/` with zstd:4. Skips itself when `/` isn't btrfs.
- Data already on disk keeps its old compression; only new writes use level 4.
  Recompress by hand: `sudo btrfs filesystem defragment -r -czstd /path`.
- snap-pac takes a snapshot before and after every pacman transaction; `snapper-cleanup.timer` removes old ones.
  Timeline snapshots are off.

### Firewall

- `/etc/ufw/ufw.conf` keeps `ENABLED=yes`; ufw.service loads the rules at boot.
- Default policy (deny incoming, allow outgoing, deny forwarding) comes from ufw's own `/etc/default/ufw`.
- Rules are added by hand (`sudo ufw allow …`); they live in ufw's own files, outside the repo.
- VMs on libvirt's `default` NAT network need: `sudo ufw route allow from 192.168.122.0/24`.

### Virtualization

- Loads only where the `virt` environment is active: on the desktop, not in the VM or on WSL.
- Monolithic `libvirtd`; `virtnetworkd` is masked so the two don't conflict.
- `firewall_backend = "iptables"` in `/etc/libvirt/network.conf`, because ufw is active.

Turning it on in the VM, to test the desktop config there:

| | |
|---|---|
| Once, without saving | `mise -E vm,virt bootstrap` |
| Permanently | `mise -E vm,virt bootstrap --save-env` |
| Back to without virt | `mise -E vm bootstrap --save-env` |
| Check | `mise config ls \| rg virt` |

Turning `virt` off doesn't undo anything: packages stay installed, `virtnetworkd` stays masked and libvirtd keeps
running. Remove by hand (`sudo pacman -Rns qemu-full virt-manager swtpm`, `sudo systemctl unmask virtnetworkd`)
or restore a VM snapshot.

### Kubernetes

- kubectl, talosctl and fluxcd come from pacman, always the latest version.
- kubectl should stay within one minor version of the cluster, and talosctl should match the Talos version.
  If the newest version gets ahead of a cluster, pin that tool as a mise tool instead
  (`[tools]`, for example `"aqua:siderolabs/talos" = "1.x"`).

### Keyring and Helium

- gnome-keyring stores secrets for apps (mainly Helium's saved passwords and cookie key), encrypted with the
  login password.
- PAM unlocks it at login (`/etc/pam.d/greetd`) and keeps its password in sync when you run `passwd`
  (`/etc/pam.d/passwd`). If root changes your password, you get one prompt for the old one.
- On niri, Helium only uses the keyring with `--password-store=gnome-libsecret`. `setup:helium` writes a user copy
  of Helium's desktop entry with that flag, and the niri `Mod+B` bind passes it too. Keep both in sync: switching
  stores between runs can lose cookies and saved passwords.
- Screen sharing in Helium on niri needs pipewire and xdg-desktop-portal-gnome.

### Flatpak

- Apps are `flatpak-user:` packages: per user, no sudo or polkit prompts.
- mise doesn't add remotes itself, so a `pre-packages` hook installs flatpak if needed and adds the user remotes
  (flathub, artcraft-oci) before the packages step. Only one module can define a given hook phase.
- The Storyteller apps (ArtCraft Launcher, GridCraft, PdfCraft, PhotoCraft, WordCraft) come from the vendor's remote
  (<https://getartcraft.com/linux>), so `flatpak update --user` updates them.
- Apps installed earlier from downloaded `.flatpak` bundles have no remote and get no updates. Uninstall them
  (`flatpak uninstall --user <ids>`; app data in `~/.var/app` stays) and run bootstrap again.

### Strata

- GTK4 file manager, installed as a mise tool (`github:lgse/strata`), since it isn't in the repos.
- mise installs only the binary, so its runtime dependencies are listed as pacman packages in the module.
  Optional extras: gvfs-smb (SMB), gvfs-mtp (Android), libraw (RAW photos).
- The desktop entry starts it with `/usr/bin/mise exec -- strata`, because the launcher doesn't inherit fish's PATH.
  Use the same pattern for other GUI apps installed as mise tools.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| A module isn't loaded outside `~/.dotfiles` | `mise bootstrap --only dotfiles`, then `mise config ls` |
| Links pointing nowhere after removing files | `find ~/.config/mise -xtype l -print -delete` |
| "interrupted file recovery needs attention" | `mise dot history --pending`, check the files, then `mise dot recover <id> --keep-current --yes` |
| A service "cannot be both masked and running" | set `enabled = false` and `state = "stopped"` next to `masked = true` |
| A socket won't start ("Socket service … not loaded") | its service is still masked; unmask the service before the socket |
| A ⚠ line from a hook | run the command it prints (usually `sudo -v && mise run setup:<module>`) |
| A hook fails without details | `HOOKS_VERBOSE=1 mise run setup:<module>` |
| Neovim: tree-sitter query errors | `nvim --headless "+lua require('nvim-treesitter').update():wait(300000)" +qa` |

---

## To watch

- **KWallet (KF6)** as a Qt6 replacement for gnome-keyring. KDE is moving KWallet to a Secret Service backend
  (ksecretd) with QtKeychain on the client side. Revisit once that transition has settled and the regressions
  (hangs in 6.14) are gone. Switching takes: `kwallet` + `kwallet-pam`, the PAM lines for greetd and passwd,
  masking gnome-keyring, and the same `--password-store=gnome-libsecret` flag for Helium.
