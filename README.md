# Dotfiles for Linux

Personal Fedora + GNOME (Wayland) workstation setup, themed around
[Dracula](https://draculatheme.com/) and driven from the terminal
(Bash + Tmux + Neovim/Vim), provisioned with **Ansible**, symlinked with
**GNU Stow**, and authenticated to GitHub via **Bitwarden**.

## Quick Start (One-Line Install)

Run this on a fresh Fedora installation:

```bash
curl -fsSL https://raw.githubusercontent.com/Segandrea/dotfiles/main/bootstrap.sh | bash
```

> **Testing a specific branch (e.g. `agy-refactor2Ansible` before merging to `main`):**
> ```bash
> DOTFILES_BRANCH=agy-refactor2Ansible curl -fsSL https://raw.githubusercontent.com/Segandrea/dotfiles/agy-refactor2Ansible/bootstrap.sh | bash
> ```

> **Heads up — opinionated Fedora bootstrap.**
> Read [How `bootstrap.sh` & Ansible work](#how-bootstrapsh--ansible-work) before
> running it. It uses `sudo`, changes the hostname (configurable), enables
> third-party repos (RPM Fusion, COPR, Terra, Flathub), installs packages and
> Flatpaks, symlinks dotfiles into `$HOME`, restores GNOME `dconf` settings, and
> optionally pulls your GitHub SSH key from Bitwarden.

## ⚠️ Disclaimer

> This repository reproduces my personal workstation after distro-hopping or a
> fresh reinstall.
>
> - **Fedora-specific** (`dnf`, RPM Fusion, COPR, Terra, Flatpak, GNOME `dconf`).
> - Contains a few **machine-specific defaults** (see
>   [Machine-specific values](#machine-specific-values)).
> - **Use at your own risk.** Treat it as a reference if you're not me.

---

## Repository Layout

```
dotfiles/
├── bootstrap.sh            # Curl-able entry point (clone -> Ansible -> Bitwarden SSH -> git remote)
├── ansible/                # Declarative Fedora provisioning
│   ├── ansible.cfg
│   ├── inventory.ini
│   ├── requirements.yml    # Ansible Galaxy collections (community.general)
│   ├── site.yml            # Main playbook
│   ├── group_vars/all.yml  # Single source of truth for packages, hostname, repos, stow list
│   └── roles/
│       ├── fedora_base/    # DNF tuning, RPM Fusion, codecs, full ffmpeg, H/W accel, OpenH264, hostname
│       ├── packages/       # COPRs, Terra, DNF CLI/GUI apps, Flathub/Flatpaks, rustup, Bitwarden CLI (bw)
│       ├── dotfiles/       # GNU Stow symlinking of stow/<pkg>/ -> $HOME
│       └── gnome/          # GNOME extensions, GNOME Flatpaks, dconf restore
├── stow/                   # GNU Stow packages (each mirrors $HOME)
│   ├── alacritty/
│   ├── autostart/
│   ├── bash/
│   ├── fd/
│   ├── gitconfig/
│   ├── gtk/
│   ├── ideavim/
│   ├── nvim/               # Minimal, well-commented Neovim config (lazy.nvim + Mason LSP + Dracula)
│   ├── readline/
│   ├── scripts/
│   ├── starship/
│   ├── tmux/
│   └── vim/
├── gnome/
│   └── settings.ini        # GNOME dconf dump restored by the `gnome` role
├── extras/
│   └── vimium-options.json # Vimium browser extension backup (imported manually)
├── install.bash            # Legacy Bash installer (kept untouched for reference)
└── TODO.md                 # Future improvements & roadmap
```

---

## How `bootstrap.sh` & Ansible Work

### 1. Bootstrap (`bootstrap.sh`)

`bootstrap.sh` is safe to pipe from `curl` (it wraps execution in `main()` and
reattaches stdin to `/dev/tty` for interactive prompts). In order, it:

1. Verifies you are on Fedora and not running as `root`.
2. Installs `git`, `ansible`, and `python3-libdnf5` via `dnf`.
3. Clones this repository to `~/Workspaces/dotfiles`.
4. Installs required Ansible Galaxy collections (`ansible/requirements.yml`).
5. Runs `ansible-playbook` (`ansible/site.yml --ask-become-pass`).
6. Uses the official **Bitwarden CLI (`bw`)** to fetch your GitHub **SSH Key**
   item (Bitwarden native SSH Key item, `type == 5`), writes the private/public
   keys to `~/.ssh/` with strict permissions (`600` / `644`), adds a
   `Host github.com` block to `~/.ssh/config` if missing, tests `ssh -T git@github.com`,
   switches the dotfiles `origin` remote to `git@github.com:Segandrea/dotfiles.git`,
   and locks the Bitwarden vault on exit.

#### Useful `bootstrap.sh` flags

```bash
# Run only specific Ansible roles
./bootstrap.sh --tags dotfiles
./bootstrap.sh --tags packages,gnome --skip-ssh

# Run only the Bitwarden GitHub SSH key + git remote step
./bootstrap.sh --only-ssh

# Specify the Bitwarden item name directly (non-interactive selection)
./bootstrap.sh --only-ssh --bw-item "GitHub SSH"
```

### 2. Running Ansible Directly

You can re-run any part of the provisioning at any time from `~/Workspaces/dotfiles/ansible`:

```bash
cd ~/Workspaces/dotfiles/ansible

# Full run
ansible-playbook site.yml --ask-become-pass

# Only re-stow dotfiles (no sudo needed once stow is installed)
ansible-playbook site.yml --tags dotfiles --ask-become-pass

# Skip hostname change or GNOME dconf restore
ansible-playbook site.yml --ask-become-pass -e set_hostname=false -e restore_gnome_dconf=false
```

Available tags: `fedora_base` (or `base`), `packages`, `dotfiles` (or `stow`), `gnome`.

All package lists, COPRs, Flatpaks, and Stow packages are defined in
[ansible/group_vars/all.yml](ansible/group_vars/all.yml).

### 3. GNU Stow Behavior

Each directory inside `stow/` mirrors `$HOME`:

```
stow/bash/
├── .bashrc                     ->  ~/.bashrc
└── .config/bash/aliases.bash   ->  ~/.config/bash/aliases.bash
```

Because every config file is symlinked back to `~/Workspaces/dotfiles/stow/`,
editing `~/.config/...` edits the repository directly and can be committed with
`git`.

- When `stow/` has **no uncommitted git changes**, the `dotfiles` Ansible role
  runs `stow --restow --adopt` followed by `git checkout -- stow/` so stock OS
  files (like Fedora's default `~/.bashrc`) are cleanly replaced by the repo's
  versions.
- When `stow/` **has local uncommitted edits**, the role automatically skips
  `--adopt` and `git checkout` so your in-progress changes are never overwritten.

To stow everything manually:

```bash
cd ~/Workspaces/dotfiles
stow --dir=stow --target="$HOME" --restow \
  alacritty autostart bash fd gitconfig gtk \
  ideavim nvim readline scripts starship tmux vim
```

### 4. Post-Installation Reminders

- **Firefox OpenH264**: enable the OpenH264 plugin in Firefox Settings if needed.
- **Nerd Font**: install **Hasklug Nerd Font** (easiest via
  [Embellish](https://flathub.org/apps/io.github.getnf.embellish), already installed).
- **JetBrains IDEs**: install [JetBrains Toolbox](https://www.jetbrains.com/toolbox-app/)
  if needed.
- **Vimium**: import `extras/vimium-options.json` in the extension's *Options*
  page (not needed if your browser syncs extension settings).

---

## Stowed Packages

| Package                   | Linked to                                  |
| ------------------------- | ------------------------------------------ |
| [Alacritty](#alacritty)   | `~/.config/alacritty/`                     |
| [Autostart](#autostart)   | `~/.config/autostart/`                     |
| [Bash](#bash)             | `~/.bashrc`, `~/.config/bash/`             |
| [Fd](#fd)                 | `~/.config/fd/`                            |
| [Gitconfig](#gitconfig)   | `~/.gitconfig`                             |
| [Gtk](#gtk)               | `~/.config/gtk-3.0/`, `~/.config/gtk-4.0/` |
| [Ideavim](#ideavim)       | `~/.config/ideavim/`                       |
| [Nvim](#nvim)             | `~/.config/nvim/`                          |
| [Readline](#readline)     | `~/.inputrc`                               |
| [Scripts](#scripts)       | `~/.local/bin/scripts/`                    |
| [Starship](#starship)     | `~/.config/starship.toml`                  |
| [Tmux](#tmux)             | `~/.config/tmux/`                          |
| [Vim](#vim)               | `~/.vimrc`                                 |

### Alacritty

Dracula colorscheme, no window decorations, and **Hasklug Nerd Font Mono**.

### Autostart

`.desktop` files launched by GNOME on login (`startupscripts.desktop` invokes
`launchStartupScripts.bash`).

### Bash

Modular shell setup where `~/.bashrc` loads focused files from `~/.config/bash/`:

- `env.bash` — environment variables, `PATH`, XDG Base Directory paths
- `aliases.bash` — shell aliases
- `functions.bash` — custom functions (`showfunctions` lists & searches them)
- `completions.bash` & `completions/` — completion loaders
- `keybindings.bash` — Bash and `fzf` keybindings

Also configures Starship, `zoxide` (replacing `cd`), automatic Tmux attach,
`nvm`, `sdkman`, and `cargo`.

### Fd

Ignore rules for `fd` (`~/.config/fd/ignore`) pruning noisy build/cache folders.

### Gitconfig

Minimal global `~/.gitconfig` (identity, editor, `main` default branch, `vimdiff`).

### Gtk

GTK 3 and GTK 4 CSS hiding client-side titlebars on apps like Chrome/Brave.

### Ideavim

IdeaVim settings (`ideavimrc`) and `which-key` descriptions (`which-key.vim`)
for JetBrains IDEs.

### Nvim

A minimal, well-commented Neovim configuration (Neovim 0.11+) built on
[lazy.nvim](https://github.com/folke/lazy.nvim) and themed with **Dracula**:

```
stow/nvim/.config/nvim/
├── init.lua                # Leader (<Space>), core modules, lazy.nvim bootstrap
└── lua/
    ├── core/
    │   ├── options.lua     # Line numbers, tabs, search, clipboard, undo
    │   └── keymaps.lua     # Core keymaps & quality-of-life autocmds
    └── plugins/
        ├── init.lua        # Dracula, Which-Key, Telescope, Treesitter, Gitsigns, Mini
        └── lsp.lua         # Mason + mason-lspconfig + nvim-lspconfig + blink.cmp
```

- **Adding an LSP server**: open `stow/nvim/.config/nvim/lua/plugins/lsp.lua`,
  add the server name to the `servers` table, and restart Neovim — Mason
  installs and enables it automatically.
- **Keybindings**: press `<Space>` and wait briefly to see all `<leader>`
  bindings via `which-key` (`<leader>ff` files, `<leader>fg` grep, `gd`
  definition, `gr` references, `K` hover, `<leader>rn` rename, `<leader>ca`
  code action, `<leader>cf` format, `[d`/`]d` diagnostics).

### Readline

`~/.inputrc` with vi editing mode, case-insensitive menu completion, mode-aware
cursor shape, and history prefix search.

### Scripts

User scripts linked to `~/.local/bin/scripts/` (`launchStartupScripts.bash` and
`startup/`).

### Starship

Compact single-line Dracula-friendly prompt with Tmux indicator, command
duration, language icons, and battery segment.

### Tmux

Dracula-themed Tmux setup with TPM auto-installation (`prefix` is `Alt+a`,
prefixless navigation with `Alt+h/j/k/l`, splits with `Alt+v`/`Alt+o`, zoom
with `Alt+m`, vi copy-mode).

### Vim

Zero-plugin `~/.vimrc` for fast, dependency-free editing (Wayland clipboard
support via `wl-copy`, relative numbers, split navigation, visual line moving).

---

## GNOME & Extras

- **`gnome/settings.ini`**: full GNOME `dconf` dump restored automatically by
  the `gnome` Ansible role. Manage manually with `dconfdump`, `dconfload`, and
  `dconfreset` aliases.
- **`extras/vimium-options.json`**: Vimium browser extension backup (imported
  manually in the extension's Options page).

## Machine-Specific Values

Adjust these in `ansible/group_vars/all.yml` or the stowed configs if reusing on
another machine:

- Hostname `hornet` (`ansible/group_vars/all.yml`, disable with `-e set_hostname=false`).
- AMD `mesa-va-drivers` hardware acceleration package (`ansible/group_vars/all.yml`).
- `huion2screen` alias (X11 drawing tablet mapping to `HDMI-2`).
- `battery-care` function (Lenovo IdeaPad `conservation_mode` sysfs path).
