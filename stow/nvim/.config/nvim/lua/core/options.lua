-- =============================================================================
-- Core Editor Options
-- =============================================================================
-- See `:help option-list` for documentation on any setting below.

local opt = vim.opt

-- Line numbers & gutter
opt.number = true          -- Show absolute line number on current line
opt.relativenumber = true  -- Show relative numbers for fast vertical jumps
opt.signcolumn = "yes"     -- Keep gutter visible so LSP/git signs don't shift text
opt.cursorline = true      -- Highlight the current line number
opt.cursorlineopt = "number"

-- Indentation & formatting
opt.expandtab = true       -- Convert tabs to spaces
opt.tabstop = 2            -- Display width of a tab character
opt.shiftwidth = 2         -- Width used by >>, <<, and auto-indent
opt.softtabstop = 2        -- Spaces inserted/deleted on <Tab>/<BS>
opt.smartindent = true     -- Auto-indent new lines based on syntax
opt.wrap = false           -- Do not soft-wrap long lines
opt.breakindent = true     -- Indent wrapped lines if wrap is enabled later

-- Search
opt.ignorecase = true      -- Case-insensitive search by default...
opt.smartcase = true       -- ...unless the pattern contains uppercase letters
opt.hlsearch = true        -- Highlight all search matches
opt.incsearch = true       -- Show matches live while typing
opt.inccommand = "split"   -- Live preview of :%s/foo/bar/ substitutions

-- Splits & scrolling
opt.splitright = true      -- Vertical splits open to the right
opt.splitbelow = true      -- Horizontal splits open below
opt.scrolloff = 5          -- Keep at least 5 lines visible above/below cursor

-- Folding (start unfolded by default)
opt.foldenable = true
opt.foldmethod = "indent"
opt.foldlevel = 99

-- Whitespace visibility & UI
opt.termguicolors = true   -- 24-bit RGB colors
opt.list = true            -- Show subtle indicators for trailing spaces/tabs
opt.listchars = { tab = "» ", trail = "•", extends = "»", precedes = "«" }
opt.fillchars = { eob = " " } -- Hide ~ on empty lines at end of buffer
opt.conceallevel = 2
opt.title = true
opt.titlestring = "%t"

-- Clipboard, undo & responsiveness
opt.clipboard = "unnamedplus" -- Sync yanks/pastes with system clipboard (Wayland/X11)
opt.undofile = true           -- Persist undo history across restarts
opt.updatetime = 250          -- Faster CursorHold (used by diagnostics & gitsigns)
opt.timeoutlen = 300          -- Wait 300ms for mapped key sequences (which-key friendly)
opt.completeopt = "menuone,noselect"
