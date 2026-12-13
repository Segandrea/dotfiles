# Role: `fedora_base`

Configures the base Fedora system before packages and desktop apps are installed.

## What It Does

1. **Optimizes `/etc/dnf/dnf.conf`** (`[main]`) using `community.general.ini_file`
   (`fastestmirror`, `max_parallel_downloads`, `defaultyes`, `keepcache`,
   `clean_requirements_on_remove`, `skip_if_unavailable`).
2. **Enables RPM Fusion Free & Nonfree** via `ansible.builtin.dnf`.
3. **Enables `fedora-cisco-openh264`** via `community.general.ini_file` (when
   the repo file exists).
4. **Upgrades existing packages** once (`dnf` with `state: latest`).
5. **Installs multimedia groups and full `ffmpeg`** (`@core`, `@multimedia`,
   `@sound-and-video`, swapping `ffmpeg-free` for `ffmpeg`).
6. **Installs OpenH264 & hardware video acceleration** (`mesa-va-drivers`,
   `libva`, `ffmpeg-libs`).
7. **Sets the system hostname** via `ansible.builtin.hostname` (controlled by
   `set_hostname` and `system_hostname` in `group_vars/all.yml`).

## Key Variables

- `set_hostname` (default `true`)
- `system_hostname` (default `hornet`)
- `dnf_config_options`, `multimedia_groups`, `openh264_packages`, `hw_accel_packages`
