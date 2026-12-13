# Extras (`extras/`)

Standalone configuration backups that are **not** symlinked by GNU Stow and are
imported manually into their respective applications.

## Contents

- `vimium-options.json` — settings backup for the
  [Vimium](https://github.com/philc/vimium) browser extension (custom key
  mappings and styling).

## Importing `vimium-options.json`

1. Open the Vimium extension **Options** page in your browser.
2. Scroll to **Backup and Restore** → click **Restore** and choose
   `extras/vimium-options.json`.
3. If your browser syncs extension settings (e.g. Brave Sync), manual import is
   only needed on a fresh profile.
