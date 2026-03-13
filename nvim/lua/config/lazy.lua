-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "

local opt = vim.opt

opt.autowrite = false -- enable auto write
opt.number = true
opt.relativenumber = true
opt.autoindent = true
opt.guicursor = "i:block"
opt.tabstop = 4
opt.shiftwidth = 4
opt.mouse = ""
opt.encoding = "utf8"
opt.hlsearch = false
opt.writebackup = false
-- opt.undodir = "~/.vim/undodir/"

opt.undodir = vim.fn.stdpath("data") .. "/undo"
opt.undofile = true
-- Create the directory if it doesn't exist
vim.fn.mkdir(vim.fn.stdpath("data") .. "/undo", "p")

opt.incsearch = true
opt.scrolloff = 4
opt.colorcolumn = "+80"
opt.signcolumn = "yes"
opt.termguicolors = true
vim.cmd("highlight Normal guibg=none")

vim.g.python3_host_prog = "/Users/s11872/.pyenv/shims/python3"
vim.g.python_host_prog = "/Users/s11872/.pyenv/shims/python"

-- Enable filetype detection, plugins, and indentation
vim.cmd('filetype plugin indent on')
-- Alternative Lua way (equivalent to above):
-- vim.filetype.add({})
-- vim.g.do_filetype_lua = 1
-- Create autogroups for different language indentation settings
local indent_group = vim.api.nvim_create_augroup('IndentSettings', { clear = true })
-- JavaScript/TypeScript indentation settings (2 spaces)
vim.api.nvim_create_autocmd('FileType', {
  group = indent_group,
  pattern = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  callback = function()
    vim.opt_local.shiftwidth = 2      -- sw=2
    vim.opt_local.softtabstop = 2     -- sts=2
    vim.opt_local.tabstop = 2         -- ts=2
    vim.opt_local.expandtab = true    -- et
  end,
})

-- Lua indentation settings (2 spaces)
vim.api.nvim_create_autocmd('FileType', {
  group = indent_group,
  pattern = 'lua',
  callback = function()
    vim.opt_local.shiftwidth = 2      -- sw=2
    vim.opt_local.softtabstop = 2     -- sts=2
    vim.opt_local.tabstop = 2         -- ts=2
    vim.opt_local.expandtab = true    -- et
  end,
})

-- Python indentation settings (4 spaces - PEP 8 standard)
vim.api.nvim_create_autocmd('FileType', {
  group = indent_group,
  pattern = 'python',
  callback = function()
    vim.opt_local.shiftwidth = 4      -- sw=4
    vim.opt_local.softtabstop = 4     -- sts=4
    vim.opt_local.tabstop = 4         -- ts=4
    vim.opt_local.expandtab = true    -- et
  end,
})

-- Copy to system clipboard in visual mode
vim.keymap.set('v', '<C-x>', '"*y', { desc = 'Copy to system clipboard' })
-- Paste from system clipboard in normal mode
vim.keymap.set('n', '<C-v>', ':r !pbpaste<CR><CR>', { desc = 'Paste from system clipboard' })


-- Key mappings for buffer management
vim.keymap.set("n", "<leader>bda", "<cmd>bufdo bd<cr>", { desc = "Close all buffers" })


vim.api.nvim_clear_autocmds({ event = "VimLeave" })

-- Split window and go to definition mapping
vim.keymap.set('n', 'gs', function()
  vim.cmd('vs')           -- Vertical split
  vim.cmd('wincmd l')     -- Move to right window
  vim.fn['coc#rpc#request']('jumpDefinition', {})  -- CoC go to definition
end, { silent = true, desc = 'Split window and go to definition' })

vim.opt.wildignore:append({
  "*/node_modules/*",
  "*/.git/*",
  "*/dist/*",
  "*/build/*",
  "*/.next/*",
  "*/coverage/*",
  "*/.vscode/*",
  "*/.idea/*",
})


-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { colorscheme = { "tokyonight", "habamax" } },
  -- install = { colorscheme = { "habamax" } },
  -- automatically check for plugin updates
  checker = { enabled = true },
  rocks = {
    hererocks = true
  }
})

-- diagram
require("diagram").setup({
  integrations = {
    require("diagram.integrations.markdown"),
    require("diagram.integrations.neorg"),
  },
  renderer_options = {
    mermaid = {
      theme = "forest",
    },
    plantuml = {
      charset = "utf-8",
    },
    d2 = {
      theme_id = 1,
    },
    gnuplot = {
      theme = "dark",
      size = "800,600",
    },
  },
})

--[[
require("lazy").setup({
  spec = {
    -- add LazyVim and import its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- import/override with your plugins
    { import = "plugins" },
  },
  defaults = {
    -- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
    -- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
    lazy = false,
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = {
    enabled = true, -- check for plugin updates periodically
    notify = false, -- notify on update
  }, -- automatically check for plugin updates
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
]]
