-- init.lua
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.termguicolors = true

-- Отключаем netrw (рекомендуется для nvim-tree)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- === НАСТРОЙКИ БУФЕРА ОБМЕНА ===
-- Проверяем ОС и настраиваем clipboard соответственно
if vim.fn.has('wsl') == 1 then
    -- Для WSL
    vim.g.clipboard = {
        name = 'WslClipboard',
        copy = {
            ['+'] = 'clip.exe',
            ['*'] = 'clip.exe',
        },
        paste = {
            ['+'] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
            ['*'] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
        },
        cache_enabled = 0,
    }
elseif vim.fn.has('unix') == 1 then
    -- Для Linux
    if vim.fn.executable('xclip') == 1 then
        -- Используем xclip если установлен
        vim.g.clipboard = {
            name = 'XClip',
            copy = {
                ['+'] = 'xclip -selection clipboard',
                ['*'] = 'xclip -selection primary',
            },
            paste = {
                ['+'] = 'xclip -selection clipboard -o',
                ['*'] = 'xclip -selection primary -o',
            },
            cache_enabled = 1,
        }
    elseif vim.fn.executable('wl-copy') == 1 and vim.fn.executable('wl-paste') == 1 then
        -- Используем wl-clipboard для Wayland
        vim.g.clipboard = {
            name = 'WlClipboard',
            copy = {
                ['+'] = 'wl-copy --foreground --type text/plain',
                ['*'] = 'wl-copy --foreground --type text/plain --primary',
            },
            paste = {
                ['+'] = 'wl-paste --no-newline',
                ['*'] = 'wl-paste --no-newline --primary',
            },
            cache_enabled = 1,
        }
    end
elseif vim.fn.has('mac') == 1 then
    -- Для macOS
    vim.g.clipboard = {
        name = 'MacClipboard',
        copy = {
            ['+'] = 'pbcopy',
            ['*'] = 'pbcopy',
        },
        paste = {
            ['+'] = 'pbpaste',
            ['*'] = 'pbpaste',
        },
        cache_enabled = 1,
    }
end

-- Включаем интеграцию с системным буфером обмена
vim.opt.clipboard = "unnamedplus"  -- Linux/macOS/WSL
-- vim.opt.clipboard = "unnamed"   -- Windows (раскомментировать если нужно)

-- === Lazy.nvim ===
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

-- === Плагины ===
require("lazy").setup({
  -- UI / Навигация
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
  "nvim-tree/nvim-tree.lua",
  "nvim-tree/nvim-web-devicons",
  "nvim-lualine/lualine.nvim",
  { "sainnhe/gruvbox-material", lazy = false, priority = 1000 },

  -- Treesitter
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },

  -- Форматирование
  "stevearc/conform.nvim",

  -- Автодополнение
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-buffer",
  "L3MON4D3/LuaSnip",

  -- LSP / Mason
  "neovim/nvim-lspconfig",           -- оставляем пока (нужен mason-lspconfig)
  "williamboman/mason.nvim",
  "williamboman/mason-lspconfig.nvim",

  -- Отладка .NET
  "mfussenegger/nvim-dap",
  { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
    
    {
    "romgrk/barbar.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    init = function() vim.g.barbar_auto_setup = false end,
    opts = {
      animation = true,
      auto_hide = false,
      tabpages = true,
      insert_at_end = true,
      clickable = true,
      icons = {
        buffer_index = true,
        filetype = { enabled = true },
        modified = { button = '●' },
        pinned = { button = '📌' },
      },
      sidebar_filetypes = {
        NvimTree = { text = ' Explorer' },
      },
    },
    }
})

-- === Цветовая схема ===
vim.g.gruvbox_material_enable_italic = true
vim.cmd.colorscheme('gruvbox-material')

-- === Nvim-tree ===
require("nvim-tree").setup({
  sort = { sorter = "case_sensitive" },
  view = { width = 40, side = "right" },
  renderer = { group_empty = true },
  filters = { dotfiles = false },
})

-- === Conform (форматирование) ===
require("conform").setup({
  formatters_by_ft = {
    python = { "isort", "black" },
    rust = { "rustfmt", lsp_format = "fallback" },
    json = { "prettierd", "prettier", stop_after_first = true },
    jsonc = { "prettierd", "prettier" },
    lua = { "stylua" },
    javascript = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "prettierd", "prettier", stop_after_first = true },
    html = { "prettierd" },
    css = { "prettierd" },
  },
})

-- === Treesitter ===
require("nvim-treesitter.configs").setup({
  ensure_installed = { "c_sharp", "javascript", "typescript", "html", "css", "sql", "lua", "python", "rust" },
  highlight = { enable = true },
  indent = { enable = true },
})

-- === Mason ===
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "ts_ls", "html", "cssls", "lua_ls", "pyright" },
  automatic_installation = true,
})

-- === nvim-cmp ===
local cmp = require("cmp")
cmp.setup({
  snippet = {
    expand = function(args)
      require("luasnip").lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
  sources = {
    { name = "nvim_lsp" },
    { name = "buffer" },
    { name = "luasnip" },
  },
})

-- === LSP Capabilities ===
-- === Современный LSP Setup с живой диагностикой ===
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- Добавляем поддержку pull-diagnostics (Neovim 0.10+)
if vim.lsp.diagnostic then
  capabilities.diagnostic = {
    pull = true,  -- Включает автоматическое обновление диагностики
  }
end

local servers = { "csharp_ls", "ts_ls", "html", "cssls", "sqls", "lua_ls", "pyright" }

for _, server in ipairs(servers) do
  local config = vim.lsp.config[server]
  if config and type(config.setup) == "function" then
    config.setup({ capabilities = capabilities })
  else
    local ok, lsp = pcall(require, "lspconfig." .. server)
    if ok then
      if server == "csharp_ls" then
        -- СПЕЦИАЛЬНО ДЛЯ csharp_ls — включаем живую диагностику!
        lsp.setup({
          capabilities = capabilities,
          handlers = {
            -- Включаем pull-диагностику (главное!)
            ["textDocument/publishDiagnostics"] = vim.lsp.with(
              vim.lsp.diagnostic.on_publish_diagnostics, {
                update_in_insert = true,     -- показывать даже в режиме вставки
                virtual_text = { prefix = "●" },
                signs = true,
                underline = true,
                severity_sort = true,
              }
            ),
          },
          -- Дополнительные настройки csharp_ls
          settings = {
            csharp = {
              enable_analyzers_support = true,
              enable_editorconfig_support = true,
            }
          },
          -- Это КЛЮЧЕВОЙ параметр!
          init_options = {
            AutomaticWorkspaceInit = true,
          },
          -- Включаем диагностику по умолчанию
          on_init = function(client)
            client.notify("workspace/didChangeConfiguration", { settings = nil })
          end,
        })
      else
        lsp.setup({ capabilities = capabilities })
      end
    end
  end
end

-- === LSP Keymaps (навешиваются только после прикрепления сервера) ===
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", {}),
  callback = function(ev)
    local opts = { buffer = ev.buf, silent = true }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
--    vim.keymap.set("n", "gD", vim.lsp.buf.peek_definition, { buffer = ev.buf, desc = "Peek Definition" }) 
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "<leader>df", vim.diagnostic.goto_next, opts)
    vim.keymap.set("n", "<leader>dp", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "<leader>dl", vim.diagnostic.open_float, opts)
  end,
})

-- === DAP (.NET Core) ===
local dap = require("dap")
local dapui = require("dapui")

dap.adapters.coreclr = {
  type = "executable",
  command = "/usr/bin/netcoredbg",  -- или полный путь: ~/.local/share/nvim/mason/bin/netcoredbg
  args = { "--interpreter=vscode" },
}

dap.configurations.cs = {
  {
    type = "coreclr",
    name = "Launch .NET",
    request = "launch",
    program = function()
      return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/net8.0/", "file")
    end,
  },
}

dapui.setup()
dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

-- DAP Hotkeys
vim.keymap.set("n", "<F5>", dap.continue, { desc = "Continue" })
vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Step Over" })
vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Step Into" })
vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Step Out" })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle Breakpoint" })
vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Toggle DAP UI" })

-- === Lualine ===
require("lualine").setup({
  options = {
    theme = "gruvbox-material",
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
  },
  sections = {
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { "filename" },
    lualine_x = { "encoding", "fileformat", "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
  tabline = {
    lualine_a = { "buffers" },  -- теперь вкладки сверху!
    lualine_z = { "tabs" },
  },
})

-- === Диагностика LSP ===
vim.diagnostic.config({
  virtual_text = { prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})

-- === Горячие клавиши ===
vim.keymap.set("n", "<C-b>", ":NvimTreeToggle<CR>", { desc = "Toggle NvimTree" })
vim.keymap.set("n", "<C-i>", function()
  require("conform").format({ async = true, lsp_fallback = true })
end, { desc = "Format code" })

vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Buffers" })

-- === ВКЛАДКИ (barbar) ===
vim.keymap.set("n", "<leader>t", "<cmd>tabnew<CR>", { desc = "New tab" })
vim.keymap.set("n", "<leader>w", "<cmd>tabclose<CR>", { desc = "Close tab" })

-- Переключение как в браузере / VS Code
vim.keymap.set("n", "<C-t>", "<cmd>tabnew<CR>", { desc = "New tab" })
-- vim.keymap.set("n", "<C-w>", "<cmd>BufferClose<CR>", { desc = "Close tab" })
vim.keymap.set("n", "<S-h>", "<cmd>BufferPrevious<CR>")
vim.keymap.set("n", "<S-l>", "<cmd>BufferNext<CR>")

-- Alt+цифра — перейти на вкладку
for i = 1, 9 do
  vim.keymap.set("n", "<A-" .. i .. ">", function()
    require("bufferline").go_to_buffer(i, true)
  end)
end
vim.keymap.set("n", "<A-0>", function()
  require("bufferline").go_to_buffer(-1, true)
end)

-- === ПРОВЕРКА БУФЕРА ОБМЕНА ===
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local clipboard_tool = ""
    if vim.fn.executable('xclip') == 1 then
      clipboard_tool = "xclip"
    elseif vim.fn.executable('wl-copy') == 1 then
      clipboard_tool = "wl-clipboard" 
    elseif vim.fn.executable('pbcopy') == 1 then
      clipboard_tool = "pbcopy"
    elseif vim.fn.executable('clip.exe') == 1 then
      clipboard_tool = "clip.exe"
    end
    
    if clipboard_tool ~= "" then
      print("✓ Clipboard: " .. clipboard_tool)
    else
      print("⚠ Clipboard: No provider found. Install xclip/wl-clipboard/pbcopy")
    end
  end
})

print("Neovim config loaded successfully!")
