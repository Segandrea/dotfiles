-- =============================================================================
-- Core Plugins (Theme, Fuzzy Finder, Syntax, Git, Keymap Hints, Editing)
-- =============================================================================
-- LSP and autocompletion live in lua/plugins/lsp.lua so they are easy to edit.

return {
  -- ---------------------------------------------------------------------------
  -- Colorscheme: Dracula (matches Alacritty & Tmux)
  -- ---------------------------------------------------------------------------
  {
    "Mofiqul/dracula.nvim",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("dracula")
    end,
  },

  -- ---------------------------------------------------------------------------
  -- Which-Key: interactive popup showing available <leader> keybindings
  -- ---------------------------------------------------------------------------
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      delay = 300,
      spec = {
        { "<leader>f", group = "Find / Format" },
        { "<leader>c", group = "Code" },
        { "<leader>g", group = "Git" },
        { "<leader>r", group = "Rename" },
      },
    },
  },

  -- ---------------------------------------------------------------------------
  -- Telescope: fuzzy finder for files, grep, buffers, help, diagnostics
  -- (Uses `fd` and `ripgrep` installed by Ansible)
  -- ---------------------------------------------------------------------------
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Live grep" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Open buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help tags" },
      { "<leader>fd", "<cmd>Telescope diagnostics<CR>", desc = "Workspace diagnostics" },
    },
    opts = {
      defaults = {
        file_ignore_patterns = { "%.git/" },
      },
    },
  },

  -- ---------------------------------------------------------------------------
  -- Treesitter: accurate syntax highlighting and indentation
  -- Add any language parser you use to `ensure_installed`.
  -- ---------------------------------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local ok, configs = pcall(require, "nvim-treesitter.configs")
      if not ok then
        return
      end
      configs.setup({
        ensure_installed = {
          "bash",
          "json",
          "lua",
          "markdown",
          "markdown_inline",
          "python",
          "toml",
          "vim",
          "vimdoc",
          "yaml",
        },
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- ---------------------------------------------------------------------------
  -- Gitsigns: git diff markers in the sign column + quick hunk actions
  -- ---------------------------------------------------------------------------
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local function bmap(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end
        bmap("n", "]h", gs.next_hunk, "Next git hunk")
        bmap("n", "[h", gs.prev_hunk, "Previous git hunk")
        bmap("n", "<leader>gp", gs.preview_hunk, "Preview git hunk")
        bmap("n", "<leader>gr", gs.reset_hunk, "Reset git hunk")
        bmap("n", "<leader>gb", gs.blame_line, "Blame current line")
      end,
    },
  },

  -- ---------------------------------------------------------------------------
  -- Lightweight editing helpers (auto-pairs & surround)
  -- ---------------------------------------------------------------------------
  { "echasnovski/mini.pairs", event = "InsertEnter", opts = {} },
  { "echasnovski/mini.surround", event = "VeryLazy", opts = {} },
}
