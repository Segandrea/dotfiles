# GNOME Configuration (`gnome/`)

Stores desktop settings for GNOME (Wayland) on Fedora Workstation.

## Contents

- `settings.ini` — a full `dconf` dump (`dconf dump /`) capturing GNOME Shell
  preferences, keybindings, Pop Shell tiling settings, input sources (`us`,
  `it`), and extension configuration.

## How It Is Applied

The [`gnome`](../ansible/roles/gnome/README.md) Ansible role automatically loads
`settings.ini` with `dconf load /`. To skip restoring it during provisioning:

```bash
cd ~/Workspaces/dotfiles/ansible
ansible-playbook site.yml --ask-become-pass -e restore_gnome_dconf=false
```

## Managing Manually

Your Bash aliases (defined in `stow/bash/.config/bash/aliases.bash`) include:

```bash
dconfdump ~/Workspaces/dotfiles/gnome/settings.ini   # export current GNOME settings
dconfload ~/Workspaces/dotfiles/gnome/settings.ini   # import settings from file
dconfreset                                           # reset all GNOME settings to defaults
```
