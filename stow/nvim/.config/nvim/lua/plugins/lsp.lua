-- =============================================================================
-- LSP & Autocompletion (Mason + nvim-lspconfig + blink.cmp)
-- =============================================================================
-- HOW TO ADD A NEW LANGUAGE SERVER:
--   1. Add its nvim-lspconfig server name to the `servers` table below.
--      (Full list: https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md)
--   2. Restart Neovim — Mason will install and enable it automatically.
--   3. You can also run `:Mason` anytime to install/update servers manually.

-- Edit this table to add, remove, or customize language servers.
local servers = {
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim" } },
        workspace = { checkThirdParty = false },
        telemetry = { enable = false },
      },
    },
  },
  bashls = {},   -- Bash scripts
  yamlls = {},   -- YAML / Ansible playbooks
  jsonls = {},   -- JSON
  pyright = {},  -- Python
  -- Uncomment any of these when you need them:
  -- rust_analyzer = {},
  -- ts_ls = {},
  -- clangd = {},
  -- gopls = {},
}

return {
  -- ---------------------------------------------------------------------------
  -- Autocompletion: blink.cmp (fast, zero-boilerplate completion menu)
  -- ---------------------------------------------------------------------------
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = "InsertEnter",
    opts = {
      -- Keymap presets: "default" (<C-y> accept), "super-tab" (<Tab> accept), "enter" (<CR> accept)
      keymap = { preset = "default" },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
    },
  },

  -- ---------------------------------------------------------------------------
  -- LSP Installer & Server Wiring: Mason + mason-lspconfig + nvim-lspconfig
  -- ---------------------------------------------------------------------------
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    config = function()
      -- Share blink.cmp completion capabilities with every LSP server
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Configure diagnostics presentation
      vim.diagnostic.config({
        severity_sort = true,
        float = { border = "rounded", source = true },
        virtual_text = { spacing = 2, prefix = "●" },
      })

      -- Apply capabilities and per-server overrides using Neovim 0.11+ native API
      vim.lsp.config("*", { capabilities = capabilities })
      for server_name, server_opts in pairs(servers) do
        if next(server_opts) ~= nil then
          vim.lsp.config(server_name, server_opts)
        end
      end

      -- Automatically install and enable every server listed in `servers`
      require("mason-lspconfig").setup({
        ensure_installed = vim.tbl_keys(servers),
        automatic_enable = true,
      })

      -- Attach buffer-local LSP keymaps only when a language server connects
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
        callback = function(event)
          local function lmap(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = "LSP: " .. desc })
          end

          lmap("n", "gd", vim.lsp.buf.definition, "Go to definition")
          lmap("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
          lmap("n", "gr", vim.lsp.buf.references, "List references")
          lmap("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
          lmap("n", "K", vim.lsp.buf.hover, "Hover documentation")
          lmap("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          lmap({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
          lmap("n", "<leader>cf", function()
            vim.lsp.buf.format({ async = true })
          end, "Format buffer")
          lmap("n", "<leader>d", vim.diagnostic.open_float, "Show line diagnostics")
          lmap("n", "[d", function()
            vim.diagnostic.jump({ count = -1, float = true })
          end, "Previous diagnostic")
          lmap("n", "]d", function()
            vim.diagnostic.jump({ count = 1, float = true })
          end, "Next diagnostic")
        end,
      })
    end,
  },
}
