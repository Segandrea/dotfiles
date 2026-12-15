# Dotfiles for Linux

Personal Fedora workstation setup (GNOME + Hyprland with **Noctalia v5**),
themed around [Dracula](https://draculatheme.com/) and driven from the terminal
(Bash + Tmux + Neovim/Vim), provisioned with **Ansible**, symlinked with
**GNU Stow**, and authenticated to GitHub via **Bitwarden**.

## Quick Start (One-Line Install)

Run on a fresh Fedora installation:

```bash
curl -fsSL https://raw.githubusercontent.com/Segandrea/dotfiles/main/bootstrap.sh | bash
```

> **Heads up — opinionated, Fedora-specific bootstrap.**
> It uses `sudo`, sets the hostname (`hornet`), enables third-party repos
> (RPM Fusion, COPR, Terra, Flathub), installs packages and Flatpaks, installs
> **Hyprland + Noctalia v5** alongside **GNOME**, symlinks dotfiles into
> `$HOME`, restores GNOME `dconf` settings, and optionally fetches your GitHub
> SSH key from Bitwarden to switch the git remote to SSH.
> Use at your own risk if you are not me.

---

## Repository Structure

Each section directory has its own `README.md` with full details:

| Path                              | Purpose                                                               |
| --------------------------------- | --------------------------------------------------------------------- |
| [`bootstrap.sh`](bootstrap.sh)    | Entry script: installs Ansible, clones repo, runs playbook, sets up Bitwarden GitHub SSH & switches remote |
| [`ansible/`](ansible/README.md)   | Ansible playbook, `group_vars/all.yml`, and modular roles (`fedora_base`, `packages`, `dotfiles`, `gnome`, `hyprland`) |
| [`stow/`](stow/README.md)         | 17 GNU Stow packages (`alacritty`, `autostart`, `bash`, `fd`, `gitconfig`, `gtk`, `hypr`, `ideavim`, `kitty`, `noctalia`, `nwg-displays`, `nvim`, `readline`, `scripts`, `starship`, `tmux`, `vim`) |
| [`gnome/`](gnome/README.md)       | GNOME `dconf` settings dump (`settings.ini`)                          |
| [`extras/`](extras/README.md)     | Non-stowed backups (`vimium-options.json`)                            |
| [`docs/`](docs/ansible.md)        | Beginner-friendly deep-dive guides & memory refreshers (`ansible.md`, ...) |
| [`install.bash`](install.bash)    | Legacy Bash installer (kept untouched for reference)                  |
| [`TODO.md`](TODO.md)              | Roadmap and future improvements                                       |

---

## What `bootstrap.sh` Does

1. Checks that the OS is Fedora and the script is not run as `root`.
2. Installs `git`, `ansible`, and `python3-libdnf5` via `dnf`.
3. Clones this repository to `~/Workspaces/dotfiles`.
4. Installs required Ansible Galaxy collections (`ansible/requirements.yml`).
5. Runs `ansible/site.yml` to configure Fedora, install packages/Flatpaks/Bitwarden CLI, stow configs into `$HOME`, restore GNOME settings, and install Hyprland + Noctalia v5.
6. Authenticates with **Bitwarden CLI (`bw`)**, lets you pick your native GitHub **SSH Key** item (`type == 5`), writes the key pair to `~/.ssh/` (`600` / `644`), adds a `Host github.com` block to `~/.ssh/config` if missing, tests `ssh -T git@github.com`, switches `origin` to `git@github.com:Segandrea/dotfiles.git`, and locks Bitwarden on exit.

### Common Commands

```bash
# Re-run only specific Ansible roles via bootstrap.sh
./bootstrap.sh --tags dotfiles --skip-ssh
./bootstrap.sh --tags hyprland,dotfiles --skip-ssh

# Run only the Bitwarden GitHub SSH key + git remote switch
./bootstrap.sh --only-ssh
./bootstrap.sh --only-ssh --bw-item "GitHub SSH"

# Run Ansible directly with variable overrides
cd ~/Workspaces/dotfiles/ansible
ansible-playbook site.yml --ask-become-pass -e set_hostname=false -e restore_gnome_dconf=false
```

---

## Post-Installation Reminders

- **Hyprland + Noctalia v5**: log out and select **Hyprland** in GDM. Noctalia v5 starts automatically via `hyprland.conf`.
- **Firefox OpenH264**: enable the OpenH264 plugin in Firefox Settings if needed.
- **Nerd Font**: install **Hasklug Nerd Font** (easiest via [Embellish](https://flathub.org/apps/io.github.getnf.embellish), already installed).
- **JetBrains IDEs**: install [JetBrains Toolbox](https://www.jetbrains.com/toolbox-app/) if needed.
- **Vimium**: import `extras/vimium-options.json` in your browser if not synced automatically.

## Machine-Specific Defaults

- Hostname `hornet` (`ansible/group_vars/all.yml`, disable with `-e set_hostname=false`)
- AMD `mesa-va-drivers` hardware video acceleration (`ansible/group_vars/all.yml`)
- `huion2screen` alias (X11 tablet mapping to `HDMI-2`)
- `battery-care` function (Lenovo IdeaPad `conservation_mode` sysfs path)
