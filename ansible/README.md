# Ansible Provisioning (`ansible/`)

Declarative Fedora workstation provisioning powered by Ansible.

> **New to Ansible?** Read the beginner-friendly walkthrough in [`docs/ansible.md`](../docs/ansible.md) for a line-by-line explanation of `ansible.cfg`, `inventory.ini`, `site.yml`, and core Ansible concepts.

## Structure

```
ansible/
├── ansible.cfg          # Local inventory, YAML output callback, roles path
├── inventory.ini        # Targets localhost with local connection
├── requirements.yml     # Required Ansible Galaxy collections (community.general)
├── site.yml             # Main playbook orchestrating all roles
├── group_vars/
│   └── all.yml          # Single source of truth for all variables & package lists
└── roles/
    ├── fedora_base/     # DNF tuning, RPM Fusion, codecs, full ffmpeg, H/W accel, hostname
    ├── packages/        # COPRs, Terra, DNF apps, Flathub/Flatpaks, rustup, Bitwarden CLI
    ├── dotfiles/        # GNU Stow symlinking of ../stow/<pkg>/ into $HOME
    ├── gnome/           # GNOME extensions, GNOME Flatpaks, dconf restore
    └── hyprland/        # Hyprland + Noctalia v5 + Wayland session dependencies
```

## Usage

Install collections once:

```bash
ansible-galaxy collection install -r ansible/requirements.yml
```

Run the playbook from inside `ansible/`:

```bash
cd ansible

# Full run
ansible-playbook site.yml --ask-become-pass

# Run only selected role(s)
ansible-playbook site.yml --tags dotfiles --ask-become-pass
ansible-playbook site.yml --tags hyprland,dotfiles --ask-become-pass

# Override variables on the command line
ansible-playbook site.yml --ask-become-pass -e set_hostname=false -e restore_gnome_dconf=false
ansible-playbook site.yml --ask-become-pass -e install_hyprland=false
```

### Available Tags

| Tag                      | Role                                          | What it does                                               |
| ------------------------ | --------------------------------------------- | ---------------------------------------------------------- |
| `fedora_base` / `base`   | [`fedora_base`](roles/fedora_base/README.md)  | DNF config, RPM Fusion, OpenH264, codecs, ffmpeg, hostname |
| `packages`               | [`packages`](roles/packages/README.md)        | COPRs, Terra, DNF CLI/GUI, Flatpaks, `rustup`, `bw` CLI    |
| `dotfiles` / `stow`      | [`dotfiles`](roles/dotfiles/README.md)        | Symlink Stow packages from `stow/` into `$HOME`            |
| `gnome`                  | [`gnome`](roles/gnome/README.md)              | GNOME Shell extensions, GNOME Flatpaks, `dconf` restore    |
| `hyprland` / `noctalia`  | [`hyprland`](roles/hyprland/README.md)        | `lionheartp/Hyprland` COPR, Hyprland, Noctalia v5, portals |

## Customization

Edit [`group_vars/all.yml`](group_vars/all.yml) to add or remove packages,
Flatpaks, COPR repos, Stow packages, or toggle optional steps (`set_hostname`,
`enable_terra_repo`, `install_rustup`, `install_bitwarden_cli`,
`restore_gnome_dconf`, `install_hyprland`, `stow_adopt_when_clean`).
