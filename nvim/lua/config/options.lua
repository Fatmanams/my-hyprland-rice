-- lua/config/options.lua
-- Editor options, LazyVim settings, and animation/transparency config
-- Loaded BEFORE lazy.nvim starts (so extras can read vim.g values)

-- Leader must be set before lazy.setup()
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- ============================================================
-- ANIMATION SETTINGS (for mini.animate, snacks, smear-cursor)
-- ============================================================
vim.g.animations_enabled = true           -- Master toggle
vim.g.smooth_scroll = true                -- Smooth scrolling (snacks.scroll)
vim.g.cursor_smear = true                 -- Cursor smear trail (smear-cursor.nvim)
vim.g.window_animations = true            -- Window open/close/resize (mini.animate)
vim.g.notify_animations = true            -- Notification fade/slide (snacks.notifier)

-- ============================================================
-- TRANSPARENCY SETTINGS
-- ============================================================
vim.g.transparency_enabled = true         -- Master toggle
vim.g.transparency_mode = "floating"      -- "floating" | "full" | "none"

-- ============================================================
-- UI ENHANCEMENTS
-- ============================================================
vim.g.winbar_enabled = true               -- Breadcrumbs/winbar
vim.g.indent_guides = true                -- Indent guides (ibl)
vim.g.rainbow_delimiters = true           -- Rainbow parentheses
vim.g.todo_comments = true                -- Highlight TODO/FIX/HACK

-- ============================================================
-- PYTHON: pyright + ruff (kept from your config)
-- ============================================================
vim.g.lazyvim_python_lsp = "pyright"      -- or "basedpyright" for stricter
vim.g.lazyvim_python_ruff = "ruff"

-- ============================================================
-- DISABLE UNUSED PROVIDERS
-- ============================================================
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- ============================================================
-- NEOVIM CORE OPTIONS
-- ============================================================
local opt = vim.opt

-- UI
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.cursorlineopt = "number"
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.smoothscroll = true         -- Native smooth scroll (Neovim 0.10+)
opt.pumheight = 15              -- Completion menu height
opt.showmode = false            -- Handled by lualine
opt.laststatus = 3              -- Global statusline
opt.winborder = "rounded"       -- Rounded borders for ALL floating windows (Neovim 0.11+)

-- Editing
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true
opt.breakindent = true
opt.linebreak = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Files
opt.undofile = true
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.autoread = true
opt.autowrite = true

-- Completion
opt.completeopt = "menu,menuone,noselect,preview"
opt.pumblend = 10               -- Slight transparency for completion menu

-- Splits
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"

-- Mouse
opt.mouse = "a"
opt.mousemoveevent = true

-- Clipboard
opt.clipboard = "unnamedplus"

-- Timing
opt.updatetime = 200
opt.timeoutlen = 300
opt.ttimeoutlen = 10

-- Wildmenu
opt.wildmode = "longest:full,full"
opt.wildoptions = "pum"

-- Folding (treesitter-based, via nvim-ufo later)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Diff
opt.diffopt:append("linematch:60")
opt.diffopt:append("algorithm:histogram")

-- ============================================================
-- DISABLE SOME LAZYVIM DEFAULTS WE'LL REPLACE
-- ============================================================
vim.g.lazyvim_cmp = "blink.cmp"      -- Use blink.cmp (not nvim-cmp)
vim.g.lazyvim_picker = "snacks"      -- Use snacks.picker (not telescope/fzf-lua)
vim.g.lazyvim_blink_main = true      -- Use blink.cmp main branch