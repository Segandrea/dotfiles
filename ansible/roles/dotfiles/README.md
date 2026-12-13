# Role: `dotfiles`

Symlinks every package listed in `stow_packages` from `stow/` into `$HOME` using
GNU Stow.

## What It Does

1. Ensures `stow` is installed via `ansible.builtin.dnf`.
2. Checks `git status --porcelain -- stow/` to see if you have uncommitted
   changes under `stow/`.
3. **When `stow/` is clean** (and `stow_adopt_when_clean: true`):
   - Runs `stow --restow --adopt` so stock OS files (like Fedora's default
     `~/.bashrc`) are absorbed instead of failing with a conflict.
   - Immediately runs `git checkout -- stow/` to restore the repository's
     versions over the adopted files.
4. **When `stow/` has uncommitted local changes**:
   - Skips `--adopt` and `git checkout` and runs plain `stow --restow` so your
     in-progress edits are never overwritten.

## Key Variables

- `dotfiles_stow_dir` (default `<repo>/stow`)
- `stow_adopt_when_clean` (default `true`)
- `stow_packages` (list of package folder names under `stow/`)
