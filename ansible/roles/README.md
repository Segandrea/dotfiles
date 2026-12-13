# Ansible Roles (`ansible/roles/`)

Roles are executed in order by [`../site.yml`](../site.yml) and share variables
defined in [`../group_vars/all.yml`](../group_vars/all.yml).

| Role                                    | Tag(s)                   | Purpose                                                           |
| --------------------------------------- | ------------------------ | ----------------------------------------------------------------- |
| [`fedora_base`](fedora_base/README.md)  | `fedora_base`, `base`    | DNF tuning, RPM Fusion, codecs, full `ffmpeg`, OpenH264, hostname |
| [`packages`](packages/README.md)        | `packages`               | COPRs, Terra, DNF apps, Flathub/Flatpaks, `rustup`, Bitwarden CLI |
| [`dotfiles`](dotfiles/README.md)        | `dotfiles`, `stow`       | GNU Stow symlinking from `stow/` into `$HOME`                     |
| [`gnome`](gnome/README.md)              | `gnome`                  | GNOME extensions, GNOME Flatpaks, `dconf` restore                 |
| [`hyprland`](hyprland/README.md)        | `hyprland`, `noctalia`   | Hyprland + Noctalia v5 + Wayland portal & polkit dependencies     |
