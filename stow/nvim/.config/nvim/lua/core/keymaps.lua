-- =============================================================================
-- Core Keymaps & Quality-of-Life Autocmds
-- =============================================================================
-- Plugin-specific and LSP keymaps live next to their plugins in lua/plugins/.

local map = vim.keymap.set

-- Clear search highlight with <Esc>
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Split navigation with Ctrl + h/j/k/l
map("n", "<C-h>", "<C-w>h", { desc = "Focus left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right window" })

-- Line start / end ergonomics (works in normal, visual, and operator-pending modes)
map({ "n", "v", "o" }, "H", "^", { desc = "Go to first non-blank character" })
map({ "n", "v", "o" }, "L", "$", { desc = "Go to end of line" })

-- Keep cursor centered when stepping through search results
map("n", "n", "nzzzv", { desc = "Next search result (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })

-- Navigate smoothly across wrapped lines when no count is given
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Redo with U (symmetric with u for undo)
map("n", "U", "<C-r>", { desc = "Redo" })

-- Keep selection after indenting or moving lines in visual mode
map("n", ">", ">>", { desc = "Indent line" })
map("n", "<", "<<", { desc = "Dedent line" })
map("v", ">", ">gv", { desc = "Indent selection" })
map("v", "<", "<gv", { desc = "Dedent selection" })
map("v", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })

-- Quick save / quit helpers
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save buffer" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })

-- -----------------------------------------------------------------------------
-- Autocmds
-- -----------------------------------------------------------------------------
local core_group = vim.api.nvim_create_augroup("CoreAutocmds", { clear = true })

-- Briefly highlight yanked text for visual feedback
vim.api.nvim_create_autocmd("TextYankPost", {
  group = core_group,
  desc = "Highlight yanked text",
  callback = function()
    vim.highlight.on_yank({ timeout = 150 })
  end,
})

-- Restore cursor to last known position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = core_group,
  desc = "Restore cursor position",
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})
