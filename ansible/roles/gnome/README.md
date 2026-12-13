# Role: `gnome`

Configures the GNOME desktop environment on Fedora Workstation (kept intact
alongside Hyprland as a backup session in GDM).

## What It Does

1. Installs GNOME Shell extensions and tools via `ansible.builtin.dnf`
   (`pop-shell`, `appindicator`, `freon`, `just-perfection`, `screen-autorotate`,
   `gnome-tweaks`, `lm_sensors`).
2. Ensures Flathub is configured and installs GNOME Flatpak apps
   (`ExtensionManager`, `Extensions`) via `community.general.flatpak`.
3. Restores `gnome/settings.ini` into `dconf` (`dconf load /`, wrapping with
   `dbus-run-session` if no graphical D-Bus session is active).

## Key Variables

- `gnome_dnf_packages`
- `gnome_flatpak_apps`
- `restore_gnome_dconf` (default `true`)
- `gnome_dconf_file` (default `<repo>/gnome/settings.ini`)
