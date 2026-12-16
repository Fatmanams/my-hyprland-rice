-- lua/config/keymaps.lua
-- Custom keymaps (leader = Space)
-- Loaded on VeryLazy event

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- ============================================================
-- GENERAL
-- ============================================================
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<leader>Q", "<cmd>qa!<cr>", { desc = "Quit All" })

-- Better window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Resize windows
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase width" })

-- Better indent
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

-- Move lines
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Buffer navigation
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
map("n", "<leader>bD", "<cmd>bdelete!<cr>", { desc = "Force delete buffer" })

-- Terminal
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map("t", "<C-h>", "<cmd>wincmd h<cr>", { desc = "Go to left window" })
map("t", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Go to lower window" })
map("t", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Go to upper window" })
map("t", "<C-l>", "<cmd>wincmd l<cr>", { desc = "Go to right window" })

-- ============================================================
-- SEARCH/REPLACE
-- ============================================================
map("n", "<leader>sr", "<cmd>GrugFar<cr>", { desc = "Search & Replace" })
map("n", "<leader>sR", function() require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } }) end, { desc = "Search & Replace (Current File)" })

-- ============================================================
-- UI TOGGLES
-- ============================================================
map("n", "<leader>ut", function() require("config.toggles").toggle("transparency_mode") end, { desc = "Cycle Transparency" })
map("n", "<leader>ua", function() require("config.toggles").toggle_all_animations() end, { desc = "Toggle All Animations" })
map("n", "<leader>uA", function() require("config.toggles").toggle("cursor_smear") end, { desc = "Toggle Cursor Smear" })
map("n", "<leader>us", function() require("config.toggles").toggle("smooth_scroll") end, { desc = "Toggle Smooth Scroll" })
map("n", "<leader>uw", function() require("config.toggles").toggle("window_animations") end, { desc = "Toggle Window Animations" })
map("n", "<leader>uI", function() require("config.toggles").toggle("indent_guides") end, { desc = "Toggle Indent Guides" })
map("n", "<leader>uR", function() require("config.toggles").toggle("rainbow_delimiters") end, { desc = "Toggle Rainbow Delimiters" })
map("n", "<leader>uT", function() require("config.toggles").toggle("todo_comments") end, { desc = "Toggle TODO Comments" })
map("n", "<leader>uB", function() require("config.toggles").toggle("winbar") end, { desc = "Toggle Winbar" })
map("n", "<leader>uf", function() require("config.toggles").toggle("autoformat") end, { desc = "Toggle Autoformat" })
map("n", "<leader>uz", function() Snacks.zen() end, { desc = "Toggle Zen Mode" })
map("n", "<leader>uZ", function() Snacks.zen.zoom() end, { desc = "Toggle Zen Zoom" })
map("n", "<leader>up", function() require("precognition").toggle() end, { desc = "Toggle Precognition" })
map("n", "<leader>uP", function() require("precognition").peek() end, { desc = "Peek Precognition" })
map("n", "<leader>uh", function() require("hardtime").toggle() end, { desc = "Toggle Hardtime" })
map("n", "<leader>uC", function() require("config.toggles").show_all() end, { desc = "Show All Toggles" })

-- ============================================================
-- FILE EXPLORER
-- ============================================================
map("n", "<leader>e", "<cmd>Neotree toggle<cr>", { desc = "Explorer" })
map("n", "<leader>E", "<cmd>Neotree toggle reveal_force_cwd<cr>", { desc = "Explorer (CWD)" })
map("n", "<leader>ge", "<cmd>Neotree float git_status<cr>", { desc = "Git Explorer" })
map("n", "<leader>be", "<cmd>Neotree float buffers<cr>", { desc = "Buffer Explorer" })

-- ============================================================
-- FIND (Snacks Picker)
-- ============================================================
map("n", "<leader><leader>", function() Snacks.picker.files() end, { desc = "Find Files" })
map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find Files" })
map("n", "<leader>fF", function() Snacks.picker.files({ hidden = true, ignored = true }) end, { desc = "Find All Files" })
map("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "Recent Files" })
map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", "<leader>fg", function() Snacks.picker.grep() end, { desc = "Grep" })
map("n", "<leader>fG", function() Snacks.picker.grep({ hidden = true, ignored = true }) end, { desc = "Grep All" })
map("n", "<leader>fw", function() Snacks.picker.grep_word() end, { desc = "Grep Word Under Cursor", mode = { "n", "x" } })
map("n", "<leader>fs", function() Snacks.picker.lsp_symbols() end, { desc = "LSP Symbols" })
map("n", "<leader>fS", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "LSP Workspace Symbols" })
map("n", "<leader>fd", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
map("n", "<leader>fD", function() Snacks.picker.diagnostics({ bufnr = 0 }) end, { desc = "Buffer Diagnostics" })
map("n", "<leader>fc", function() Snacks.picker.commands() end, { desc = "Commands" })
map("n", "<leader>fk", function() Snacks.picker.keymaps() end, { desc = "Keymaps" })
map("n", "<leader>fh", function() Snacks.picker.help() end, { desc = "Help Pages" })
map("n", "<leader>fm", function() Snacks.picker.man() end, { desc = "Man Pages" })
map("n", "<leader>fC", function() Snacks.picker.colorschemes() end, { desc = "Colorschemes" })
map("n", "<leader>fn", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, { desc = "Neovim Config" })

-- ============================================================
-- GIT
-- ============================================================
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit" })
map("n", "<leader>gG", "<cmd>LazyGitConfig<cr>", { desc = "LazyGit Config" })
map("n", "<leader>gf", "<cmd>LazyGitCurrentFile<cr>", { desc = "LazyGit Current File" })
map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Diffview Open" })
map("n", "<leader>gD", "<cmd>DiffviewClose<cr>", { desc = "Diffview Close" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory<cr>", { desc = "Diffview File History" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", { desc = "Diffview Current File History" })
map("n", "<leader>gc", function() Snacks.picker.git_log() end, { desc = "Git Log" })
map("n", "<leader>gC", function() Snacks.picker.git_log_line() end, { desc = "Git Log Line" })
map("n", "<leader>gs", function() Snacks.picker.git_status() end, { desc = "Git Status" })
map("n", "<leader>gb", function() Snacks.picker.git_branches() end, { desc = "Git Branches" })

-- ============================================================
-- LSP
-- ============================================================
map("n", "K", vim.lsp.buf.hover, { desc = "Hover Documentation" })
map("n", "gK", vim.lsp.buf.signature_help, { desc = "Signature Help" })
map("n", "gd", function() Snacks.picker.lsp_definitions() end, { desc = "Goto Definition" })
map("n", "gD", function() Snacks.picker.lsp_declarations() end, { desc = "Goto Declaration" })
map("n", "gr", function() Snacks.picker.lsp_references() end, { desc = "References" })
map("n", "gi", function() Snacks.picker.lsp_implementations() end, { desc = "Implementations" })
map("n", "gt", function() Snacks.picker.lsp_type_definitions() end, { desc = "Type Definitions" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
map("n", "<leader>cr", function() return ":IncRename " .. vim.fn.expand("<cword>") end, { expr = true, desc = "Incremental Rename" })
map("n", "<leader>cf", function() vim.lsp.buf.format({ async = true }) end, { desc = "Format" })
map("n", "<leader>cl", vim.lsp.codelens.run, { desc = "Code Lens" })
map("n", "<leader>cd", function() vim.diagnostic.open_float() end, { desc = "Line Diagnostics" })
map("n", "[d", function() vim.diagnostic.goto_prev({ severity = { min = vim.diagnostic.severity.WARN } }) end, { desc = "Prev Diagnostic" })
map("n", "]d", function() vim.diagnostic.goto_next({ severity = { min = vim.diagnostic.severity.WARN } }) end, { desc = "Next Diagnostic" })
map("n", "[e", function() vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.ERROR }) end, { desc = "Prev Error" })
map("n", "]e", function() vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR }) end, { desc = "Next Error" })

-- ============================================================
-- DEBUG
-- ============================================================
map("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "Toggle Breakpoint" })
map("n", "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, { desc = "Conditional Breakpoint" })
map("n", "<leader>dc", function() require("dap").continue() end, { desc = "Continue" })
map("n", "<leader>dC", function() require("dap").run_to_cursor() end, { desc = "Run to Cursor" })
map("n", "<leader>di", function() require("dap").step_into() end, { desc = "Step Into" })
map("n", "<leader>dj", function() require("dap").step_over() end, { desc = "Step Over" })
map("n", "<leader>dk", function() require("dap").step_out() end, { desc = "Step Out" })
map("n", "<leader>dr", function() require("dap").repl.toggle() end, { desc = "Toggle REPL" })
map("n", "<leader>dl", function() require("dap").run_last() end, { desc = "Run Last" })
map("n", "<leader>dt", function() require("dap").terminate() end, { desc = "Terminate" })
map("n", "<leader>du", function() require("dapui").toggle() end, { desc = "Toggle DAP UI" })
map("n", "<leader>de", function() require("dapui").eval() end, { desc = "Evaluate", mode = { "n", "v" } })
map("n", "<leader>cv", "<cmd>VenvSelect<cr>", { desc = "Select VirtualEnv" })

-- ============================================================
-- TESTS (Neotest)
-- ============================================================
map("n", "<leader>tr", function() require("neotest").run.run() end, { desc = "Run Nearest Test" })
map("n", "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, { desc = "Run File Tests" })
map("n", "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, { desc = "Debug Nearest Test" })
map("n", "<leader>ts", function() require("neotest").summary.toggle() end, { desc = "Test Summary" })
map("n", "<leader>to", function() require("neotest").output.open({ enter = true }) end, { desc = "Test Output" })
map("n", "<leader>tp", function() require("neotest").output_panel.toggle() end, { desc = "Test Output Panel" })

-- ============================================================
-- HARPOON
-- ============================================================
map("n", "<leader>ha", function() require("harpoon"):list():add() end, { desc = "Harpoon Add File" })
map("n", "<leader>hh", function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, { desc = "Harpoon Menu" })
map("n", "<leader>h1", function() require("harpoon"):list():select(1) end, { desc = "Harpoon File 1" })
map("n", "<leader>h2", function() require("harpoon"):list():select(2) end, { desc = "Harpoon File 2" })
map("n", "<leader>h3", function() require("harpoon"):list():select(3) end, { desc = "Harpoon File 3" })
map("n", "<leader>h4", function() require("harpoon"):list():select(4) end, { desc = "Harpoon File 4" })
map("n", "<leader>hp", function() require("harpoon"):list():prev() end, { desc = "Harpoon Prev" })
map("n", "<leader>hn", function() require("harpoon"):list():next() end, { desc = "Harpoon Next" })

-- ============================================================
-- MISC
-- ============================================================
map("n", "<leader>uu", "<cmd>UndotreeToggle<cr>", { desc = "UndoTree" })
map("n", "<leader>.", function() Snacks.scratch() end, { desc = "Scratch Buffer" })
map("n", "<leader>S", function() Snacks.scratch.select() end, { desc = "Select Scratch Buffer" })
map("n", "<leader>tt", function() Snacks.terminal() end, { desc = "Terminal" })
map("n", "<leader>tg", function() Snacks.lazygit() end, { desc = "LazyGit" })
map("n", "<leader>;", function() require("dropbar.api").pick() end, { desc = "Pick from Winbar" })
map("n", "[;", function() require("dropbar.api").goto_context_start() end, { desc = "Go to Context Start" })
map("n", "];", function() require("dropbar.api").select_next_context() end, { desc = "Select Next Context" })

-- Which-key
map("n", "<leader>?", function() require("which-key").show({ global = false }) end, { desc = "Buffer Keymaps" })
map("n", "<leader>w?", function() require("which-key").show({ global = true }) end, { desc = "All Keymaps" })

-- Flash
map({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash Jump" })
map({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash Treesitter" })

-- Load toggles module
require("config.toggles")