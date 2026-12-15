# Stowed Dotfiles (`stow/`)

Each subdirectory here is a [GNU Stow](https://www.gnu.org/software/stow/)
package whose internal layout mirrors `$HOME`:

```
stow/bash/
├── .bashrc                     ->  ~/.bashrc
└── .config/bash/aliases.bash   ->  ~/.config/bash/aliases.bash
```

> **Why is there no `README.md` inside `stow/<package>/`?**
> Every file placed at the root of a Stow package is symlinked directly into
> `$HOME`. Putting a `README.md` inside each package would attempt to symlink
> `~/README.md` multiple times and cause Stow conflicts. All package
> documentation lives here instead.

## Manual Stow Commands

```bash
cd ~/Workspaces/dotfiles

# Link (or re-link) all packages
stow --dir=stow --target="$HOME" --restow \
  alacritty autostart bash fd gitconfig gtk hypr \
  ideavim kitty noctalia nwg-displays nvim readline scripts starship tmux vim

# Link a single package
stow --dir=stow --target="$HOME" --restow hypr

# Unlink a package
stow --dir=stow --target="$HOME" --delete hypr
```

## Packages

| Package      | Target in `$HOME`                                         | Summary                                                                    |
| ------------ | --------------------------------------------------------- | -------------------------------------------------------------------------- |
| `alacritty`  | `~/.config/alacritty/`                                    | Dracula theme, borderless window, Hasklug Nerd Font Mono                   |
| `autostart`  | `~/.config/autostart/`                                    | GNOME login `.desktop` entry running `launchStartupScripts.bash`           |
| `bash`       | `~/.bashrc`, `~/.config/bash/`                            | Modular Bash config (`env`, `aliases`, `functions`, `completions`, `keybindings`), Starship, `zoxide`, Tmux auto-attach, `nvm`, `sdkman`, `cargo` |
| `fd`         | `~/.config/fd/`                                           | Global ignore rules for `fd` pruning build/cache directories               |
| `gitconfig`  | `~/.gitconfig`                                            | User identity, default branch `main`, editor & `vimdiff` settings          |
| `gtk`        | `~/.config/gtk-3.0/`, `~/.config/gtk-4.0/`                | CSS hiding client-side titlebars on apps like Chrome/Brave                 |
| `hypr`       | `~/.config/hypr/`, `~/.config/xdg-desktop-portal/`        | Hyprland + Noctalia v5 config with 1-to-1 GNOME + Pop Shell keybindings, Dracula visuals, workspace rules, and portal coexistence |
| `ideavim`    | `~/.config/ideavim/`                                      | JetBrains IdeaVim config (`ideavimrc`) + `which-key.vim` descriptions      |
| `kitty`      | `~/.config/kitty/`                                        | Dracula theme, borderless window, Hasklug Nerd Font Mono                   |
| `noctalia`   | `~/.config/noctalia/`                                     | Noctalia v5 TOML configuration (theme source & template integrations)      |
| `nwg-displays` | `~/.config/nwg-displays/`                               | `nwg-displays` GUI preferences and saved multi-monitor layout profiles     |
| `nvim`       | `~/.config/nvim/`                                         | Minimal, well-commented Neovim 0.11+ config (`lazy.nvim`, Mason LSP, `blink.cmp`, Telescope, Treesitter, Dracula) |
| `readline`   | `~/.inputrc`                                              | Vi mode, case-insensitive menu completion, mode cursor, history search     |
| `scripts`    | `~/.local/bin/scripts/`                                   | Personal scripts (`launchStartupScripts.bash`, `startup/random-wallpaper.bash`) |
| `starship`   | `~/.config/starship.toml`                                 | Compact single-line Dracula prompt with Tmux indicator and battery status  |
| `tmux`       | `~/.config/tmux/`                                         | Dracula theme, TPM auto-install, `Alt+a` prefix, prefixless `Alt+h/j/k/l` navigation, vi copy-mode |
| `vim`        | `~/.vimrc`                                                | Zero-plugin Vim config with Wayland clipboard (`wl-copy`) and QoL remaps   |

## Highlights: Hyprland + Noctalia v5 (`stow/hypr/`)

`stow/hypr/.config/hypr/hyprland.lua` starts `noctalia` automatically, loads
`monitors.lua` and `workspaces.lua` (managed visually via `nwg-displays`), and
replicates your GNOME + Pop Shell shortcuts from `gnome/settings.ini`:

- **Focus / Move**: `Super + h/j/k/l` (focus), `Super + Alt + h/j/k/l` (move tile), `Super + Shift + Arrows` (move to monitor)
- **Windows**: `Super + q` / `Alt + F4` (close), `Super + m` (maximize), `Super + f` (toggle float), `Alt + Esc` / `Super + Esc` (cycle)
- **Workspaces**: `Super + 1..9` (switch), `Super + Shift + 1..9` (move), `Super + Ctrl + h/l` (prev/next), `Super + Shift + h/j/k/l` (move relative)
- **Noctalia v5**: `Super + /` (launcher), `Super + v` (control center / notifications), `Ctrl + Alt + Del` (lock screen), hardware volume/brightness OSD keys
- **Apps & Media**: `Super + t` (Alacritty), `Super + w` (Brave), `Super + p` (`nwg-displays` monitor & workspace manager), `Super + n` / `Super + Shift + n` / `Super + Shift + p` (Spotify via `playerctl`), `Super + i` / `Super + Shift + i` (switch `us`/`it` keyboard layout), `Super + d` (toggle inactive window dimming)
- **Workspace rules**: W1 browsers, W2 Obsidian/Xournal++, W3 JetBrains IDEs, W4 Telegram, W5 Spotify

`stow/hypr/.config/xdg-desktop-portal/hyprland-portals.conf` ensures Hyprland
and GNOME portals coexist cleanly.

## Highlights: Neovim (`stow/nvim/`)

5 small, documented files:

- `init.lua` — `<Space>` leader, core modules, `lazy.nvim` bootstrap
- `lua/core/options.lua` — line numbers, indentation, search, clipboard, undo
- `lua/core/keymaps.lua` — navigation, visual line moves, yank highlight, cursor restore
- `lua/plugins/init.lua` — Dracula, `which-key`, Telescope, Treesitter, Gitsigns, `mini.pairs`, `mini.surround`
- `lua/plugins/lsp.lua` — Mason + `mason-lspconfig` + `nvim-lspconfig` + `blink.cmp` (edit the `servers` table at the top to add LSPs)

## Adding a New Package

1. Create `stow/<name>/` mirroring the target path inside `$HOME`.
2. Add `<name>` to `stow_packages` in [`../ansible/group_vars/all.yml`](../ansible/group_vars/all.yml).
3. Run `ansible-playbook site.yml --tags dotfiles --ask-become-pass` (or `stow --dir=stow --target="$HOME" <name>`).
