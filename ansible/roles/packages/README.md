# Role: `packages`

Installs third-party repositories, CLI utilities, GUI apps, Flatpaks, Rust, and
the official Bitwarden CLI.

## What It Does

1. **COPR repositories**: enables `atim/starship` and `zeno/scrcpy` via
   `community.general.copr`.
2. **Terra repository**: installs `terra-release` from Fyra Labs when not
   already present (`enable_terra_repo`).
3. **DNF packages**: installs `dnf_cli_packages` and `dnf_gui_packages`
   (`alacritty`, `kitty`, `neovim`, `tmux`, `starship`, `fzf`, `ripgrep`,
   `fd-find`, `nodejs`/`npm` for Mason LSPs, `wl-clipboard`, etc.).
4. **Flatpak / Flathub**: adds the system `flathub` remote via
   `community.general.flatpak_remote` and installs `flatpak_apps` via
   `community.general.flatpak`.
5. **Rust toolchain**: installs `rustup` non-interactively (`--no-modify-path`)
   if `~/.cargo/bin/rustup` is not present.
6. **Bitwarden CLI (`bw`)**: downloads and extracts the official standalone
   Linux binary to `/usr/local/bin/bw`.

## Key Variables

- `copr_repos`, `enable_terra_repo`
- `dnf_cli_packages`, `dnf_gui_packages`
- `flathub_url`, `flatpak_apps`
- `install_rustup`, `install_bitwarden_cli`, `bitwarden_cli_url`, `bitwarden_cli_dest`
