-- === Базовые настройки ===
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.termguicolors = true
-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- === Пакетный менеджер lazy.nvim ===
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

-- === Плагины ===
require("lazy").setup({
  -- Навигация и интерфейс
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },

  "nvim-lualine/lualine.nvim",
  { "sainnhe/everforest",
    mlazy = false,
      priority = 1000,
      config = function()
        -- Optionally configure and load the colorscheme
        -- directly inside the plugin declaration.
        vim.g.everforest_enable_italic = true
        vim.cmd.colorscheme('everforest')
      end
  },
  { "nvim-tree/nvim-tree.lua", dependencies = { "nvim-tree/nvim-web-devicons", } },

  -- Автодополнение
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-buffer",
  "L3MON4D3/LuaSnip",

  -- LSP
  "neovim/nvim-lspconfig",
  "williamboman/mason.nvim",
  "williamboman/mason-lspconfig.nvim",

  -- Отладка
  "mfussenegger/nvim-dap",
  { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
})

require("nvim-tree").setup({
  sort = {
    sorter = "case_sensitive",
  },
  view = {
    width = 40,
    side = "right", 
  },
  renderer = {
    group_empty = true,
  },
  filters = {
    dotfiles = false,
  },
})

-- === Treesitter ===
require("nvim-treesitter.configs").setup({
  ensure_installed = { "c_sharp", "javascript", "html", "css", "sql", "lua" },
  highlight = { enable = true },
})

-- === Mason / LSP ===
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "csharp_ls", "ts_ls", "html", "cssls", "sqls" },
})

-- === nvim-cmp ===
local cmp = require("cmp")
cmp.setup({
  snippet = { expand = function(args) require("luasnip").lsp_expand(args.body) end },
  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({ { name = "nvim_lsp" }, { name = "buffer" } })
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- === Универсальный LSP блок (работает на всех версиях Neovim >=0.9) ===
local lspconfig = require("lspconfig")
local servers = { "csharp_ls", "ts_ls", "html", "cssls", "sqls" }

for _, server in ipairs(servers) do
  local ok, cfg = pcall(function() return vim.lsp.config[server] end)
  if ok and cfg and cfg.setup then
    -- Новый API (Neovim 0.11+)
    cfg.setup({ capabilities = capabilities })
  else
    -- Старый API (через nvim-lspconfig)
    if lspconfig[server] then
      lspconfig[server].setup({ capabilities = capabilities })
    end
  end
end

-- === DAP / C# отладка ===
local dap = require("dap")
local dapui = require("dapui")

dap.adapters.coreclr = {
  type = "executable",
  command = "/usr/bin/netcoredbg", -- путь к netcoredbg
  args = { "--interpreter=vscode" },
}

dap.configurations.cs = {
  {
    type = "coreclr",
    name = "Launch - .NET",
    request = "launch",
    program = function()
      return vim.fn.input('Path to dll: ', vim.fn.getcwd() .. '/bin/Debug/net8.0/', 'file')
    end,
  },
}

dapui.setup()

-- Автооткрытие и закрытие DAP UI
dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
dap.listeners.before.event_exited["dapui_config"]     = function() dapui.close() end

-- Горячие клавиши DAP
vim.keymap.set("n", "<F5>", dap.continue)
vim.keymap.set("n", "<F10>", dap.step_over)
vim.keymap.set("n", "<F11>", dap.step_into)
vim.keymap.set("n", "<F12>", dap.step_out)
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint)
vim.keymap.set("n", "<leader>du", dapui.toggle)

-- === Lualine ===
require("lualine").setup({ options = { theme = "gruvbox" } })

-- === Диагностика LSP ===
vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})

-- Keymaps
vim.keymap.set('n', '<C-b>', ':NvimTreeToggle<CR>')
