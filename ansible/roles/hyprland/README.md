# Role: `hyprland`

Installs **Hyprland** and **Noctalia v5** alongside GNOME so both sessions are
selectable from GDM.

## What It Does

1. Enables the `lionheartp/Hyprland` and `tofik/nwg-shell` COPR repositories via
   `community.general.copr`.
2. Installs `hyprland_packages` via `ansible.builtin.dnf`:
   - `hyprland` — Wayland dynamic tiling compositor
   - `hyprland-guiutils` — native GUI dialogs (ANR, permission prompts, update/donation screens)
   - `noctalia` — Noctalia Shell v5 (swap for `noctalia-git` in `group_vars/all.yml` if you prefer git snapshots)
   - `nwg-displays` — visual GUI for monitor layouts, profiles, and workspace-to-monitor assignments
   - `xdg-desktop-portal-hyprland` — Wayland desktop portal for Hyprland
   - `xdg-desktop-portal-gtk` — GTK fallback portal (used for file chooser and non-Hyprland interfaces)
   - `hyprpolkitagent` — authentication agent
   - `pavucontrol` — PulseAudio/PipeWire volume control and per-app audio routing GUI
   - `grim`, `slurp`, `brightnessctl` — Wayland screenshot & brightness helpers

Configuration files (`hyprland.lua`, `monitors.lua`, `workspaces.lua`,
`noctalia.lua`, and `hyprland-portals.conf`) are symlinked by the
[`dotfiles`](../dotfiles/README.md) role from `stow/hypr/`, and `nwg-displays`
preferences/profiles from `stow/nwg-displays/`.

## Key Variables

- `install_hyprland` (default `true` — skip with `-e install_hyprland=false`)
- `hyprland_copr_repos` (default `lionheartp/Hyprland`, `tofik/nwg-shell`)
- `hyprland_packages`
