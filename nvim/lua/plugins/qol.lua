-- lua/plugins/qol.lua
-- Quality of life plugins: flash, grug-far, harpoon, treesitter-context, render-markdown, fidget, inc-rename, snacks extras

return {
  -- ============================================================
  -- FLASH.NVIM - Jump labels with animated search
  -- ============================================================
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        search = { enabled = true },
        char = { enabled = true, keys = { "f", "F", "t", "T", ";", "," } },
      },
      jump = { autojump = false },
      label = { uppercase = false, rainbow = { enabled = true } },
      highlight = { backdrop = true, matches = true },
      prompt = { enabled = true, prefix = { { "⚡", "FlashPromptIcon" } } },
    },
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash Jump" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Flash Remote" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Flash Treesitter Search" },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
    },
  },

  -- ============================================================
  -- GRUG-FAR.NVIM - Project-wide search and replace
  -- ============================================================
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      { "<leader>sr", function() require("grug-far").open({ transient = true }) end, desc = "Search & Replace" },
      { "<leader>sR", function() require("grug-far").open({ transient = true, prefills = { paths = vim.fn.expand("%") } }) end, desc = "Search & Replace (Current File)" },
    },
    opts = {
      headerMaxWidth = 80,
      transient = true,
      windowCreationCommand = "botright vsplit",
      keymaps = {
        replace = { n = "<leader>r" },
        qflist = { n = "<leader>q" },
        syncLocations = { n = "<leader>s" },
        historyOpen = { n = "<leader>h" },
        historyAdd = { n = "<leader>a" },
        refresh = { n = "<leader>f" },
        gotoLocation = { n = "<enter>" },
        pickHistoryEntry = { n = "<enter>" },
        abort = { n = "<esc>" },
      },
    },
  },

  -- ============================================================
  -- HARPOON 2 - Fast file switching (4-key marks)
  -- ============================================================
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ha", function() require("harpoon"):list():add() end, desc = "Harpoon Add File" },
      { "<leader>hh", function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, desc = "Harpoon Menu" },
      { "<leader>h1", function() require("harpoon"):list():select(1) end, desc = "Harpoon File 1" },
      { "<leader>h2", function() require("harpoon"):list():select(2) end, desc = "Harpoon File 2" },
      { "<leader>h3", function() require("harpoon"):list():select(3) end, desc = "Harpoon File 3" },
      { "<leader>h4", function() require("harpoon"):list():select(4) end, desc = "Harpoon File 4" },
      { "<leader>hp", function() require("harpoon"):list():prev() end, desc = "Harpoon Prev" },
      { "<leader>hn", function() require("harpoon"):list():next() end, desc = "Harpoon Next" },
    },
    config = function()
      require("harpoon"):setup({
        settings = {
          save_on_toggle = true,
          sync_on_ui_close = true,
        },
      })
    end,
  },

  -- ============================================================
  -- TREESITTER-CONTEXT - Sticky function header at top
  -- ============================================================
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      enable = true,
      max_lines = 3,
      min_window_height = 20,
      line_numbers = true,
      multiline_threshold = 1,
      trim_scope = "outer",
      mode = "cursor",
      separator = "─",
      zindex = 20,
      on_attach = nil,
    },
    keys = {
      { "<leader>ut", function() require("treesitter-context").toggle() end, desc = "Toggle Treesitter Context" },
    },
  },

  -- ============================================================
  -- NVIM-UFO - Better folds (LSP/treesitter-based)
  -- ============================================================
  {
    "kevinhwang91/nvim-ufo",
    dependencies = { "kevinhwang91/promise-async" },
    event = "BufReadPost",
    opts = {
      provider_selector = function(_, filetype, _)
        return { "treesitter", "indent" }
      end,
      open_fold_hl_timeout = 150,
      close_fold_kinds_for_ft = {
        default = { "imports", "comment" },
      },
    },
    config = function(_, opts)
      vim.o.foldcolumn = "1"
      vim.o.foldlevel = 99
      vim.o.foldlevelstart = 99
      vim.o.foldenable = true
      require("ufo").setup(opts)
    end,
    keys = {
      { "zR", function() require("ufo").openAllFolds() end, desc = "Open All Folds" },
      { "zM", function() require("ufo").closeAllFolds() end, desc = "Close All Folds" },
      { "zr", function() require("ufo").openFoldsExceptKinds() end, desc = "Open Folds Except Kinds" },
      { "zm", function() require("ufo").closeFoldsWith() end, desc = "Close Folds With" },
      { "zp", function() require("ufo").peekFoldedLinesUnderCursor() end, desc = "Peek Fold" },
    },
  },

  -- ============================================================
  -- RENDER-MARKDOWN.NVIM - Pretty markdown in-editor
  -- ============================================================
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "md", "mdx" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.icons" },
    opts = {
      heading = {
        enabled = true,
        sign = true,
        position = "overlay",
        icons = { "█ ", "██ ", "███ ", "████ ", "█████ ", "██████ " },
        signs = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        width = "full",
        left_margin = 0,
        left_pad = 0,
        right_pad = 0,
        min_width = 0,
        border = true,
        border_virtual = true,
        border_prefix = false,
        above = "▄",
        below = "▀",
        backgrounds = {
          "RenderMarkdownH1Bg", "RenderMarkdownH2Bg", "RenderMarkdownH3Bg",
          "RenderMarkdownH4Bg", "RenderMarkdownH5Bg", "RenderMarkdownH6Bg",
        },
        foregrounds = {
          "RenderMarkdownH1", "RenderMarkdownH2", "RenderMarkdownH3",
          "RenderMarkdownH4", "RenderMarkdownH5", "RenderMarkdownH6",
        },
      },
      code = {
        enabled = true,
        sign = true,
        style = "full",
        position = "left",
        language_pad = 0,
        language_name = true,
        disable_background = { "diff" },
        width = "full",
        left_margin = 0,
        left_pad = 0,
        right_pad = 0,
        min_width = 0,
        border = "thin",
        above = "▄",
        below = "▀",
        highlight = "RenderMarkdownCode",
        highlight_inline = "RenderMarkdownCodeInline",
      },
      dash = {
        enabled = true,
        icon = "─",
        width = "full",
        highlight = "RenderMarkdownDash",
      },
      bullet = {
        enabled = true,
        icons = { "●", "○", "◆", "◇" },
        ordered_icons = function(ctx) return ctx.value .. "." end,
        left_pad = 0,
        right_pad = 1,
        highlight = "RenderMarkdownBullet",
      },
      checkbox = {
        enabled = true,
        position = "inline",
        unchecked = { icon = "󰄱 ", highlight = "RenderMarkdownUnchecked", scope_highlight = nil },
        checked = { icon = "󰱒 ", highlight = "RenderMarkdownChecked", scope_highlight = nil },
        custom = {
          todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo", scope_highlight = nil },
        },
      },
      quote = { enabled = true, icon = "▌", highlight = "RenderMarkdownQuote" },
      pipe_table = { enabled = true, preset = "round", style = "full" },
      callout = {
        note = { raw = "[!NOTE]", rendered = "󰋽 Note", highlight = "RenderMarkdownInfo" },
        tip = { raw = "[!TIP]", rendered = "󰌶 Tip", highlight = "RenderMarkdownSuccess" },
        important = { raw = "[!IMPORTANT]", rendered = "󰅾 Important", highlight = "RenderMarkdownHint" },
        warning = { raw = "[!WARNING]", rendered = "󰀪 Warning", highlight = "RenderMarkdownWarn" },
        caution = { raw = "[!CAUTION]", rendered = "󰳦 Caution", highlight = "RenderMarkdownError" },
      },
      link = { enabled = true, image = "󰥶 ", email = "󰀓 ", hyperlink = "󰌹 " },
      sign = { enabled = true, highlight = "RenderMarkdownSign" },
      latex = { enabled = true, converter = "latex2text", highlight = "RenderMarkdownMath" },
      html = { enabled = true, comment = { enabled = true, highlight = "RenderMarkdownHtmlComment" } },
      win_options = { conceallevel = { default = 2, rendered = 3 }, concealcursor = { default = "", rendered = "" } },
    },
  },

  -- ============================================================
  -- FIDGET.NVIM - LSP progress in corner
  -- ============================================================
  {
    "j-hui/fidget.nvim",
    event = "LspAttach",
    opts = {
      progress = {
        display = {
          done_icon = "✓",
          progress_icon = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
        },
      },
      notification = {
        window = { border = "rounded", winblend = 0 },
      },
    },
  },

  -- ============================================================
  -- INC-RENAME.NVIM - Live LSP rename preview
  -- ============================================================
  {
    "smjonas/inc-rename.nvim",
    cmd = "IncRename",
    keys = {
      { "<leader>cr", function() return ":IncRename " .. vim.fn.expand("<cword>") end, expr = true, desc = "Incremental Rename" },
    },
    opts = {
      input_buffer_type = "dressing",
      preview_empty_name = false,
      show_message = true,
      save_in_cmdline_history = true,
    },
  },

  -- ============================================================
  -- SNACKS EXTRAS - Zen, Bigfile, Scratch, Terminal
  -- ============================================================
  {
    "folke/snacks.nvim",
    opts = {
      -- Zen mode
      zen = {
        enabled = true,
        toggles = { dim = true, git_signs = false, mini_indent = false, diagnostics = false },
        show = { statusline = false, tabline = false },
        win = { style = "zen", border = "rounded" },
        on_open = function() vim.g.zen_mode = true end,
        on_close = function() vim.g.zen_mode = false end,
      },
      -- Bigfile protection
      bigfile = {
        enabled = true,
        notify = true,
        size = 1.5 * 1024 * 1024, -- 1.5MB
        line_length = 1000,
      },
      -- Scratch buffers
      scratch = {
        enabled = true,
        ft = "markdown",
        win = { style = "scratch" },
      },
      -- Terminal
      terminal = {
        enabled = true,
        win = { style = "terminal", border = "rounded" },
      },
      -- Image viewer
      image = {
        enabled = true,
        doc = { enabled = true, inline = true, float = true },
      },
    },
    keys = {
      { "<leader>z", function() Snacks.zen() end, desc = "Zen Mode" },
      { "<leader>Z", function() Snacks.zen.zoom() end, desc = "Zen Zoom" },
      { "<leader>.", function() Snacks.scratch() end, desc = "Scratch Buffer" },
      { "<leader>S", function() Snacks.scratch.select() end, desc = "Select Scratch Buffer" },
      { "<leader>tt", function() Snacks.terminal() end, desc = "Terminal" },
      { "<leader>tg", function() Snacks.lazygit() end, desc = "LazyGit" },
    },
  },

  -- ============================================================
  -- UNDOTREE - Undo history visualizer
  -- ============================================================
  {
    "mbbill/undotree",
    cmd = "UndotreeToggle",
    keys = { { "<leader>uu", "<cmd>UndotreeToggle<cr>", desc = "UndoTree" } },
    config = function()
      vim.g.undotree_WindowLayout = 2
      vim.g.undotree_SplitWidth = 40
      vim.g.undotree_SetFocusWhenToggle = 1
    end,
  },

  -- ============================================================
  -- NEOTEST - Test runner
  -- ============================================================
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "antoinemadec/FixCursorHold.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
      "nvim-neotest/neotest-go",
      "rouge8/neotest-rust",
      "nvim-neotest/neotest-jest",
    },
    keys = {
      { "<leader>tr", function() require("neotest").run.run() end, desc = "Run Nearest Test" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run File Tests" },
      { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug Nearest Test" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test Summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Test Output" },
      { "<leader>tp", function() require("neotest").output_panel.toggle() end, desc = "Test Output Panel" },
    },
    opts = {
      adapters = {
        ["neotest-python"] = { dap = { justMyCode = false }, runner = "pytest" },
        ["neotest-go"] = { experimental = { test_table = true } },
        ["neotest-rust"] = { args = { "--no-capture" } },
        ["neotest-jest"] = { jestCommand = "npm test --", jestConfigFile = "jest.config.js" },
      },
    },
    config = function(_, opts)
      require("neotest").setup(opts)
    end,
  },
}