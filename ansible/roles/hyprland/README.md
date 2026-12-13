# Role: `hyprland`

Installs **Hyprland** and **Noctalia v5** alongside GNOME so both sessions are
selectable from GDM.

## What It Does

1. Enables the `lionheartp/Hyprland` COPR repository via
   `community.general.copr`.
2. Installs `hyprland_packages` via `ansible.builtin.dnf`:
   - `hyprland` — Wayland dynamic tiling compositor
   - `noctalia` — Noctalia Shell v5 (swap for `noctalia-git` in `group_vars/all.yml` if you prefer git snapshots)
   - `xdg-desktop-portal-hyprland` — Wayland desktop portal for Hyprland
   - `hyprpolkitagent` — authentication agent
   - `grim`, `slurp`, `brightnessctl` — Wayland screenshot & brightness helpers

Configuration files (`hyprland.conf` and `hyprland-portals.conf`) are symlinked
by the [`dotfiles`](../dotfiles/README.md) role from `stow/hypr/`.

## Key Variables

- `install_hyprland` (default `true` — skip with `-e install_hyprland=false`)
- `hyprland_copr_repo` (default `lionheartp/Hyprland`)
- `hyprland_packages`
