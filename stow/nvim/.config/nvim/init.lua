-- =============================================================================
-- Neovim Configuration Entry Point
-- =============================================================================
-- Minimal, well-commented setup using lazy.nvim, Mason + LSP, blink.cmp,
-- Telescope, Treesitter, and the Dracula colorscheme.
--
-- File layout:
--   init.lua                 -> Leader keys, core modules, lazy.nvim bootstrap
--   lua/core/options.lua     -> Editor behavior (tabs, search, clipboard, undo)
--   lua/core/keymaps.lua     -> Core keymaps and small quality-of-life autocmds
--   lua/plugins/init.lua     -> Theme, Telescope, Treesitter, Which-Key, Gitsigns
--   lua/plugins/lsp.lua      -> LSP servers (Mason), completion (blink.cmp), keymaps

-- Set <Space> as leader BEFORE loading plugins so plugin mappings pick it up
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Load core editor options, keymaps, and autocmds
require("core.options")
require("core.keymaps")

-- -----------------------------------------------------------------------------
-- Bootstrap lazy.nvim (plugin manager) automatically on first launch
-- -----------------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
  end
end
vim.opt.rtp:prepend(lazypath)

-- Load every plugin spec file inside lua/plugins/
require("lazy").setup("plugins", {
  install = { colorscheme = { "dracula" } },
  change_detection = { notify = false },
})
