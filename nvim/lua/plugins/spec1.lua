return {
  -- ============================= THEMES & UI =============================
  -- Only load one default theme
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 3000,
    config = function()
      vim.cmd([[colorscheme tokyonight]])
    end,
  },
  
  -- Other themes (lazy loaded)
  { "ellisonleao/gruvbox.nvim", lazy = true },
  { "ntk148v/habamax.nvim", dependencies = { "rktjmp/lush.nvim" }, lazy = true },
  { "rafi/awesome-vim-colorschemes", lazy = true },
  { "rebelot/kanagawa.nvim", commit = "fc2e308", lazy = true },
  
  -- UI enhancements
  { "nvim-tree/nvim-web-devicons", opts = {} },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "tokyonight",
        globalstatus = true,
      },
    },
  },
  
  { "vim-airline/vim-airline", enabled = false }, -- Disabled since using lualine
  { "ryanoasis/vim-devicons", lazy = true },
  { "ap/vim-css-color", ft = { "css", "scss", "html" } },
  { "pacha/vem-tabline", event = "VeryLazy" },
  
  -- ============================= FILE EXPLORER =============================
  {
    "preservim/nerdtree",
    cmd = { "NERDTreeToggle", "NERDTree", "NERDTreeFind" },
    dependencies = { "Xuyuanp/nerdtree-git-plugin" },
    keys = {
      { "<C-t>", "<cmd>NERDTreeToggle<cr>", desc = "Toggle NERDTree" },
    },
    config = function()
      vim.g.NERDTreeWinSize = 60
      vim.g.NERDTreeGitStatusIndicatorMapCustom = {
        Modified = "✹",
        Staged = "✚",
        Untracked = "✭",
        Renamed = "➜",
        Unmerged = "═",
        Deleted = "✖",
        Dirty = "✗",
        Ignored = "☒",
        Clean = "✔︎",
        Unknown = "?",
      }
      vim.g.NERDTreeGitStatusUseNerdFonts = 1
    end,
  },
  
  -- ============================= TREESITTER =============================
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = true,  -- Enable lazy loading
    event = { "BufReadPre", "BufNewFile" },
    auto_install = true,
    opts = {
      ensure_installed = {
        "bash",
        "html",
        "javascript",
        "json",
        "lua",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "regex",
        "tsx",
        "typescript",
        "vim",
        "yaml",
      },
      highlight = { enable = true },
      indent = { enable = true },
    },
    config = function()
      require('nvim-treesitter.configs').setup({
        ensure_installed = { "python" },
        highlight = { enable = true },
        -- Automatically install missing parsers when entering buffer
        auto_install = true,
      })
    end,
  },
  
  -- ============================= GIT INTEGRATION =============================
  {
    "lewis6991/gitsigns.nvim",
    lazy = false,
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
      },
    },
    keys = {
      { "<leader>hp", function() require("gitsigns").preview_hunk() end, desc = "Preview hunk" },
      { "<leader>ghs", function() require("gitsigns").stage_hunk() end, desc = "Stage hunk" },
      { "<leader>ghu", function() require("gitsigns").undo_stage_hunk() end, desc = "Undo staged hunk" },
      -- Navigation
      { "]c", function() require("gitsigns").nav_hunk('next') end, mode='n', desc = "Next hunk/diff" },
      { "[c", function() require("gitsigns").nav_hunk('prev') end, mode='n', desc = "Previous hunk/diff" },
    },
  },
  
  { "tpope/vim-fugitive", cmd = { "Git", "G" } },
  { "APZelos/blamer.nvim", cmd = "BlamerToggle" },
  
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>dvo", "<cmd>DiffviewOpen<cr>", desc = "Diffview Open" },
      { "<leader>dvc", "<cmd>DiffviewClose<cr>", desc = "Diffview Close" },
      { "<leader>dvh", "<cmd>DiffviewFileHistory<cr>", desc = "Diffview File History" },
    },
  },
  
  -- ============================= LSP & COMPLETION =============================
  {
    "neoclide/coc.nvim",
    branch = "release",
    event = { "BufReadPre", "BufNewFile" },
    init = function()
      vim.cmd([[
        function! CheckBackspace() abort
          let col = col('.') - 1
          return !col || getline('.')[col - 1]  =~# '\s'
        endfunction
      ]])
    end,
    config = function()
      vim.g.coc_global_extensions = {
        "coc-json",
        "coc-tsserver",
        "coc-eslint",
        "coc-prettier",
        "coc-pyright",
      }
      
      -- Key mappings
      local keyset = vim.keymap.set
      local opts = { silent = true, noremap = true, expr = true, replace_keycodes = false }
      
      -- Completion
      keyset("i", "<TAB>", 'coc#pum#visible() ? coc#pum#next(1) : CheckBackspace() ? "\\<Tab>" : coc#refresh()', opts)
      keyset("i", "<S-TAB>", 'coc#pum#visible() ? coc#pum#prev(1) : "\\<C-h>"', opts)
      keyset("i", "<CR>", 'coc#pum#visible() ? coc#pum#confirm() : "\\<C-g>u\\<CR>\\<c-r>=coc#on_enter()\\<CR>"', opts)
      
      -- GoTo code navigation
      keyset("n", "gd", "<Plug>(coc-definition)", { silent = true })
      keyset("n", "gy", "<Plug>(coc-type-definition)", { silent = true })
      keyset("n", "gi", "<Plug>(coc-implementation)", { silent = true })
      keyset("n", "gr", "<Plug>(coc-references)", { silent = true })
      
      -- Documentation
      keyset("n", "K", function()
        local ok, coc_action = pcall(vim.fn.CocAction, "hasProvider", "hover")
        if ok and coc_action then
          vim.fn.CocActionAsync("doHover")
        else
          vim.lsp.buf.hover()
        end
      end, { silent = true })
    end,
  },
  
  -- ============================= FUZZY FINDER =============================
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<C-p>", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
      { "<leader>fp", "<cmd>Telescope git_files<cr>", desc = "Git files" },
      { "<leader>fs", "<cmd>Telescope git_status<cr>", desc = "Git status" },
      { "<leader>ft", "<cmd>Telescope git_stash<cr>", desc = "Git stash" },
    },
    opts = {
      defaults = {
        layout_strategy = "horizontal",
        layout_config = { prompt_position = "top" },
        sorting_strategy = "ascending",
        winblend = 0,
        mappings = {
          i = {
            ["<C-u>"] = false,
            ["<C-d>"] = false,
          },
        },
      },
    },
  },
  
  -- FZF (optional, can be removed if using Telescope)
  {
    "junegunn/fzf",
    build = function()
      vim.fn["fzf#install"]()
    end,
    enabled = false, -- Disabled by default since Telescope is preferred
  },
  { "junegunn/fzf.vim", enabled = false },
  
  -- ============================= EDITING ENHANCEMENTS =============================
  { "tpope/vim-surround", event = { "BufReadPost", "BufNewFile" } },
  { "terryma/vim-multiple-cursors", event = "VeryLazy" },
  
  -- {
  --   "jiangmiao/auto-pairs",
  --   event = "InsertEnter",
  --   config = function()
  --     vim.g.AutoPairsMapCR = 0
  --     vim.g.AutoPairs = {
  --       ["("] = ")",
  --       ["["] = "]",
  --       ["{"] = "}",
  --       ["'"] = "'",
  --       ['"'] = '"',
  --       ["`"] = "`",
  --     }
  --   end,
  -- },
  
  {
    "alvan/vim-closetag",
    ft = {
      "html",
      "xhtml",
      "phtml",
      "php",
      "jsx",
      "javascript",
      "typescript",
      "typescriptreact",
      "javascriptreact",
    },
    config = function()
      vim.g.closetag_filenames = "*.html,*.xhtml,*.phtml,*.php,*.jsx,*.js"
      vim.g.closetag_xhtml_filenames = "*.xhtml,*.jsx"
      vim.g.closetag_filetypes = "html,xhtml,phtml,jsx,javascript.jsx"
      vim.g.closetag_xhtml_filetypes = "xhtml,jsx"
      vim.g.closetag_emptyTags_caseSensitive = 1
      vim.g.closetag_regions = {
        ["typescript.tsx"] = "jsxRegion,tsxRegion",
        ["javascript.jsx"] = "jsxRegion",
        ["typescriptreact"] = "jsxRegion,tsxRegion",
        ["javascriptreact"] = "jsxRegion",
      }
      vim.g.closetag_shortcut = ">"
      vim.g.closetag_close_shortcut = "<leader>>"
    end,
  },
  
  -- ============================= LINTING & FORMATTING =============================
  {
    "dense-analysis/ale",
    lazy = false,
    config = function()
      vim.g.ale_linters = {
        python = { "flake8", "pylint", "isort", "ruff" },
        typescript = { "eslint" },
        json = { "jsonlint" },
      }
      
      vim.g.ale_fixers = {
        python = { "black", "ruff" },
        typescript = { "eslint", "prettier" },
        ["*"] = { "remove_trailing_lines", "trim_whitespace" },
        json = { "prettier", "jq" },
      }
      
      vim.g.ale_python_auto_poetry = 1
      vim.g.ale_python_flake8_options = "-m flake8 --ignore=E501"
      vim.g.ale_python_autopep8_options = "-m autopep8"
      vim.g.ale_python_isort_options = "-m isort"
      vim.g.ale_python_black_options = "-m black"
      vim.g.ale_python_autoflake_options = "-m autoflake"
    end,
    keys = {
      { "<leader>af", "<cmd>ALEFix ruff_format<cr>", desc = "ALE Fix with ruff" },
      -- navigate between errors and warnings
      { "<C-S-K>", "<Plug>(ale_previous_wrap)", mode = "n", desc = "Previous ALE error/warning" },
      { "<C-S-J>", "<Plug>(ale_next_wrap)", mode = "n", desc = "Next ALE error/warning" },
    },
  },
  
  { "vim-autoformat/vim-autoformat", cmd = "Autoformat" },
  
  -- ============================= LANGUAGE SPECIFIC =============================
  -- JavaScript/React
  { "pangloss/vim-javascript", ft = { "javascript", "javascriptreact" } },
  { "mxw/vim-jsx", ft = { "javascript", "javascriptreact" } },
  { "neoclide/vim-jsx-improve", ft = { "javascript", "javascriptreact" } },
  {
    "kristijanhusak/vim-js-file-import",
    ft = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
    build = "npm install",
  },
  
  -- Markdown
  {
    "preservim/vim-markdown",
    ft = "markdown",
    dependencies = { "godlygeek/tabular" },
  },
  {
    "iamcco/markdown-preview.nvim",
    ft = "markdown",
    build = "cd app && npx --yes yarn install",
  },
  
  -- ============================= SNIPPETS =============================
  -- { "SirVer/ultisnips", event = "InsertEnter", enable=false },
  { "honza/vim-snippets", event = "InsertEnter" },
  { "mlaursen/vim-react-snippets", ft = { "javascript", "javascriptreact", "typescript", "typescriptreact" } },
  
  -- ============================= DEBUG TOOLS =============================
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "mfussenegger/nvim-dap-python",
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
    },
    ft = "python",
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      
      require("dap-python").setup("~/.virtualenvs/debugpy/bin/python")
      
      dapui.setup({
        layouts = {
          {
            elements = {
              { id = "scopes", size = 0.25 },
              { id = "breakpoints", size = 0.25 },
              { id = "stacks", size = 0.25 },
              { id = "watches", size = 0.25 },
            },
            position = "left",
            size = 40,
          },
          {
            elements = {
              { id = "repl", size = 0.5 },
              { id = "console", size = 0.5 },
            },
            position = "bottom",
            size = 10,
          },
        },
      })
      
      -- Auto open/close dapui
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end
    end,
    keys = {
      { "<leader>dj", function() require("dap").continue() end, desc = "Debug: Continue" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Debug: Step Over" },
      { "<leader>db", function() require("dap").step_back() end, desc = "Debug: Step Back" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Debug: Step Into" },
      { "<leader>dc", function() require("dap").disconnect({ terminateDebuggee = true }) end, desc = "Debug: Disconnect" },
      { "<leader>b", function() require("dap").toggle_breakpoint() end, desc = "Debug: Toggle Breakpoint" },
      { "<leader>ds", function() require("dap-python").debug_selection() end, mode = "v", desc = "Debug: Debug Selection" },
    },
  },
  
  -- ============================= AI ASSISTANTS =============================
  {
    "github/copilot.vim",
    event = "InsertEnter",
    config = function()
      vim.g.copilot_no_tab_map = true
      vim.api.nvim_set_hl(0, "CopilotSuggestion", { fg = "#00aaaa", italic = true })
    end,
    keys = {
      {
        "<C-J>",
        'copilot#Accept("\\<CR>")',
        mode = "i",
        expr = true,
        replace_keycodes = false,
        desc = "Accept Copilot suggestion",
      },
      { "<Right>", "<Plug>(copilot-next)", mode = "i", desc = "Next Copilot suggestion" },
      { "<Left>", "<Plug>(copilot-previous)", mode = "i", desc = "Previous Copilot suggestion" },
      { "<Esc>", "<Plug>(copilot-dismiss)", mode = "i", desc = "Dismiss Copilot suggestion" },
    },
  },
  
  {
    "CopilotC-Nvim/CopilotChat.nvim",
    branch = "main",
    dependencies = {
      "github/copilot.vim",
      "nvim-lua/plenary.nvim",
    },
    cmd = { "CopilotChat", "CopilotChatToggle" },
    config = function()
      require("CopilotChat").setup({
        debug = false,
        model = "claude-4.5-sonnet",
        temperature = 0.1,
        show_help = "yes",
        mappings = {
          close = {
            normal = 'q',
            insert = '<C-q>'
          }
        },
        prompts = {
          Buffer = { prompt = "Explain currently opened buffer by Japanese language." },
          Explain = { prompt = "Explain how it works by Japanese language." },
          Review = { prompt = "Review the following code and provide concise suggestions by Japanese language." },
          Tests = {
            prompt = [[
Briefly explain how the currently opened buffer works, then generate unit tests only using `pytest` library if context of testing library.
Analyze current code, identifying key behaviors to create focused and effective test cases for every class and functions.
The test cases should includes these principles:
- Happy Path
- Error Case
- Edge Case
Separate these cases into different test functions or different methods in the same test class.]],
          },
          Refactor = { prompt = "Refactor the code to improve clarity and readability by PEP8 standard." },
          Docs = { prompt = "Generate documentation for the selected code." },
        },
      })
    end,
    keys = {
      { "<leader>cb", "<cmd>CopilotChatBuffer<cr>", desc = "CopilotChat - Buffer" },
      { "<leader>ce", "<cmd>CopilotChatExplain<cr>", desc = "CopilotChat - Explain" },
      { "<leader>ct", "<cmd>CopilotChatTests<cr>", desc = "CopilotChat - Tests" },
      { "<leader>cr", "<cmd>CopilotChatRefactor<cr>", desc = "CopilotChat - Refactor" },
      { "<leader>ci", "<cmd>CopilotChatToggle<cr>", desc = "CopilotChat - Toggle" },
      { "<leader>cd", "<cmd>CopilotChatDocs<cr>", desc = "CopilotChat - Docs" },
      { "<leader>ccs", "<cmd>CopilotChatCommit<cr>", desc = "CopilotChat - Commit" },
    },
  },
  
  -- MCP Hub and Avante
  {
    "ravitemer/mcphub.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
    },
    event = "VeryLazy",
    build = "npm install -g mcp-hub@latest",  -- Installs `mcp-hub` node binary globally
    config = function()
        require("mcphub").setup()
    end,
  },

  {
    "yetone/avante.nvim",
    -- if you want to build from source then do `make BUILD_FROM_SOURCE=true`
    -- ⚠️ must add this setting! ! !
    build = function()
      -- conditionally use the correct build system for the current OS
      if vim.fn.has("win32") == 1 then
        return "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false"
      else
        return "make"
      end
    end,
    event = "VeryLazy",
    version = false, -- Never set this value to "*"! Never!
    ---@module 'avante'
    ---@type avante.Config
    opts = {
      provider = "azure",
      providers = {
        azure = {
          endpoint = "https://aoai-techlab-mcp.openai.azure.com",
          deployment = "gpt-4.1-mini",
          api_version = "2025-01-01-preview",
          timeout = 30000,
          extra_request_body = {
            temperature = 1,
            max_completion_tokens = 20480,
            reasoning_effort = "medium",
          },
        },
      },
    },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      --- The below dependencies are optional,
      "echasnovski/mini.pick", -- for file_selector provider mini.pick
      "nvim-telescope/telescope.nvim", -- for file_selector provider telescope
      "hrsh7th/nvim-cmp", -- autocompletion for avante commands and mentions
      "ibhagwan/fzf-lua", -- for file_selector provider fzf
      "stevearc/dressing.nvim", -- for input provider dressing
      "folke/snacks.nvim", -- for input provider snacks
      "nvim-tree/nvim-web-devicons", -- or echasnovski/mini.icons
      "zbirenbaum/copilot.lua", -- for providers='copilot'
      {
        -- support for image pasting
        "HakonHarnes/img-clip.nvim",
        event = "VeryLazy",
        opts = {
          -- recommended settings
          default = {
            embed_image_as_base64 = false,
            prompt_for_file_name = false,
            drag_and_drop = {
              insert_mode = true,
            },
            -- required for Windows users
            use_absolute_path = true,
          },
        },
      },
      {
        -- Make sure to set this up properly if you have lazy=true
        'MeanderingProgrammer/render-markdown.nvim',
        opts = {
          file_types = { "markdown", "Avante" },
        },
        ft = { "markdown", "Avante" },
      },
    },
  },

  -- {
  --     "folke/snacks.nvim", -- for input provider snacks
  --     lazy = false,
  -- },
  
  -- ============================= VISUAL ENHANCEMENTS =============================
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    dependencies = { "TheGLander/indent-rainbowline.nvim" },
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local ibl = require("ibl")
      local rainbow = require("indent-rainbowline")
      ibl.setup(rainbow.make_opts({}, {
        color_transparency = 0.15,
        colors = { 0xffff40, 0x79ff79, 0xff79ff, 0x4fecec },
      }))
    end,
  },
  
  -- ============================= UTILITIES =============================
  { "tc50cal/vim-terminal", cmd = { "TerminalSplit", "TerminalVSplit", "TerminalTab" } },
  { "preservim/tagbar", cmd = "TagbarToggle" },
  { "ludovicchabant/vim-gutentags", event = { "BufReadPost", "BufNewFile" } },
  { "wfxr/minimap.vim", cmd = { "Minimap", "MinimapToggle" } },
  { "folke/trouble.nvim", cmd = { "Trouble", "TroubleToggle" } },
  
  -- ============================= MASON =============================
  {
    "williamboman/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate" },
    opts = {
      ensure_installed = {
        "stylua",
        "shellcheck",
        "shfmt",
        "flake8",
        "black",
        "ruff",
        "prettier",
      },
    },
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    },
  },
  {
    "RRethy/vim-illuminate",
    lazy = false,
    opts = {
      delay = 200,
      large_file_cutoff = 2000,
      large_file_overrides = {
        providers = { "lsp" },
      },
    },
    config = function(_, opts)
      require("illuminate").configure(opts)
    end,
  },
  {
    "folke/trouble.nvim",
    opts = {}, -- for default options, refer to the configuration section for custom setup.
    cmd = "Trouble",
    keys = {
      {"]d", "<cmd>lua require('trouble').next( { jump = true, skip_groups = true} ) <cr>", desc="Jump to next trouble item"},
      {"[d", "<cmd>lua require('trouble').prev( { jump = true, skip_groups = true} ) <cr>", desc="Jump to previous trouble item"}
    }
  },
  -- Diagram
  {
    "3rd/diagram.nvim",
    dependencies = {
      { "3rd/image.nvim", opts = {} }, -- you'd probably want to configure image.nvim manually instead of doing this
    },
    opts = { 
      -- Disable automatic rendering for manual-only workflow
      events = {
        render_buffer = {}, -- Empty = no automatic rendering
        clear_buffer = { "BufLeave" },
      },
      renderer_options = {
        mermaid = {
          background = nil, -- nil | "transparent" | "white" | "#hex"
          theme = "dark", -- nil | "default" | "dark" | "forest" | "neutral"
          scale = 1, -- nil | 1 (default) | 2  | 3 | ...
          width = 800, -- nil | 800 | 400 | ...
          height = 600, -- nil | 600 | 300 | ...
          cli_args = nil, -- nil | { "--no-sandbox" } | { "-p", "/path/to/puppeteer" } | ...
        },
        plantuml = {
          charset = nil,
          cli_args = nil, -- nil | { "-Djava.awt.headless=true" } | ...
        },
        d2 = {
          theme_id = nil,
          dark_theme_id = nil,
          scale = nil,
          layout = nil,
          sketch = nil,
          cli_args = nil, -- nil | { "--pad", "0" } | ...
        },
        gnuplot = {
          size = nil, -- nil | "800,600" | ...
          font = nil, -- nil | "Arial,12" | ...
          theme = nil, -- nil | "light" | "dark" | custom theme string
          cli_args = nil, -- nil | { "-p" } | { "-c", "config.plt" } | ...
        },
      }
    },
    keys = {
      {
        "K", -- or any key you prefer
        function()
          require("diagram").show_diagram_hover()
        end,
        mode = "n",
        ft = { "markdown", "norg" }, -- Only in these filetypes
        desc = "Show diagram in new tab",
      },
    },
  },
  -- {
  --   "neovim/nvim-lspconfig",
  --   opts = {
  --     inlay_hints = { enabled = false },
  --   },
  -- },
}
