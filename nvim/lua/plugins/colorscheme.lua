-- lua/plugins/colorscheme.lua
-- Tokyo Night colorscheme with Monokai syntax overrides
-- + lualine statusline, mini.icons, indent guides, rainbow delimiters, colorizer

local c = {
  pink = "#f92672",
  orange = "#fd971f",
  yellow = "#e6db74",
  green = "#a6e22e",
  blue = "#66d9ef",
  purple = "#ae81ff",
  comment = "#75715e",
  text = "#f8f8f2",
}

return {
  -- ============================================================
  -- TOKYO NIGHT COLORSCHEME (with your Monokai syntax colors)
  -- ============================================================
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",           -- "storm" | "night" | "moon" | "day"
      transparent = false,       -- We handle transparency via highlights (Piece 3)
      terminal_colors = true,
      styles = {
        comments = { italic = true },
        keywords = { italic = false },
        functions = { bold = false },
        variables = {},
        sidebars = "transparent", -- Sidebar (neo-tree) background
        floats = "transparent",   -- Floating windows background
      },
      sidebars = { "qf", "help", "neo-tree", "trouble", "lazy", "mason" },
      on_highlights = function(hl, colors)
        -- ========== YOUR MONOKAI SYNTAX OVERRIDES ==========
        hl.Comment = { fg = c.comment, italic = true }
        hl["@comment"] = { fg = c.comment, italic = true }

        hl.Keyword = { fg = c.pink }
        hl["@keyword"] = { fg = c.pink }
        hl["@keyword.function"] = { fg = c.pink }
        hl["@keyword.return"] = { fg = c.pink }
        hl["@keyword.import"] = { fg = c.pink }
        hl["@operator"] = { fg = c.pink }
        hl["@tag"] = { fg = c.pink }

        hl.String = { fg = c.yellow }
        hl["@string"] = { fg = c.yellow }

        hl.Function = { fg = c.green }
        hl["@function"] = { fg = c.green }
        hl["@function.call"] = { fg = c.green }
        hl["@function.method"] = { fg = c.green }
        hl["@function.method.call"] = { fg = c.green }
        hl["@function.macro"] = { fg = c.green }
        hl["@constructor"] = { fg = c.green }
        hl["@attribute"] = { fg = c.green }

        hl.Type = { fg = c.blue, italic = true }
        hl["@type"] = { fg = c.blue, italic = true }
        hl["@type.builtin"] = { fg = c.blue, italic = true }

        hl.Number = { fg = c.purple }
        hl["@number"] = { fg = c.purple }
        hl["@boolean"] = { fg = c.purple }
        hl["@constant"] = { fg = c.purple }
        hl["@constant.builtin"] = { fg = c.purple }

        hl["@variable"] = { fg = c.text }
        hl["@variable.builtin"] = { fg = c.orange, italic = true }
        hl["@variable.parameter"] = { fg = c.orange, italic = true }
        hl["@property"] = { fg = c.text }

        -- LSP semantic tokens follow the same colors
        hl["@lsp.type.function"] = { link = "@function" }
        hl["@lsp.type.method"] = { link = "@function.method" }
        hl["@lsp.type.macro"] = { link = "@function.macro" }
        hl["@lsp.type.parameter"] = { link = "@variable.parameter" }
        hl["@lsp.type.variable"] = { link = "@variable" }
        hl["@lsp.type.property"] = { link = "@property" }
        hl["@lsp.type.type"] = { link = "@type" }
        hl["@lsp.type.class"] = { link = "@type" }
        hl["@lsp.type.struct"] = { link = "@type" }
        hl["@lsp.type.enum"] = { link = "@type" }
        hl["@lsp.type.keyword"] = { link = "@keyword" }

        -- ========== SEMI-TRANSPARENT FLOATING WINDOWS ==========
        -- (Piece 3 will enhance this, but base transparency here)
        local floating_bg = "NONE"
        hl.NormalFloat = { bg = floating_bg }
        hl.FloatBorder = { fg = colors.blue, bg = floating_bg }
        hl.FloatTitle = { fg = colors.blue, bg = floating_bg, bold = true }
        hl.Pmenu = { bg = floating_bg }
        hl.PmenuSel = { bg = colors.bg_highlight }
        hl.PmenuSbar = { bg = floating_bg }
        hl.PmenuThumb = { bg = colors.fg_gutter }

        -- WhichKey, Notify, Noice, Telescope, etc.
        hl.WhichKeyFloat = { bg = floating_bg }
        hl.NoicePopup = { bg = floating_bg }
        hl.NoicePopupBorder = { fg = colors.blue, bg = floating_bg }
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  -- ============================================================
  -- LUALINE STATLINE (Tokyo Night theme, git, diagnostics, etc.)
  -- ============================================================
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      -- Custom icons (replaces lazyvim.config.icons)
      local icons = {
        diagnostics = {
          Error = " ",
          Warn = " ",
          Hint = " ",
          Info = " ",
        },
        git = {
          added = " ",
          modified = " ",
          removed = " ",
        },
        kinds = {
          Array = " ",
          Boolean = " ",
          Class = " ",
          Color = " ",
          Constant = " ",
          Constructor = " ",
          Enum = " ",
          EnumMember = " ",
          Event = " ",
          Field = " ",
          File = " ",
          Folder = " ",
          Function = " ",
          Interface = " ",
          Key = " ",
          Keyword = " ",
          Method = " ",
          Module = " ",
          Namespace = " ",
          Null = " ",
          Number = " ",
          Object = " ",
          Operator = " ",
          Package = " ",
          Property = " ",
          Reference = " ",
          Snippet = " ",
          String = " ",
          Struct = " ",
          Text = " ",
          TypeParameter = " ",
          Unit = " ",
          Value = " ",
          Variable = " ",
        },
      }
      return {
        options = {
          theme = "tokyonight",
          globalstatus = true,
          disabled_filetypes = { statusline = { "dashboard", "alpha", "starter" } },
          component_separators = { left = "│", right = "│" },
          section_separators = { left = "", right = "" },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = {
            { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
            { "filename", path = 1, symbols = { modified = "●", readonly = "🔒", unnamed = "" } },
            { "navic", color_correction = "dynamic" }, -- Breadcrumbs (winbar) - shows in statusline too
          },
          lualine_x = {
            { "lsp_status", icon = "LSP", symbols = { done = "✓", working = "..." } },
            { "encoding" },
            { "fileformat" },
            { "filetype" },
          },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
        extensions = { "neo-tree", "trouble", "lazy", "mason", "quickfix" },
      }
    end,
  },

  -- ============================================================
  -- MINI.ICONS (Nerd Font icons everywhere - lighter than nvim-web-devicons)
  -- ============================================================
  {
    "echasnovski/mini.icons",
    lazy = true,
    opts = {
      style = "glyph", -- "glyph" | "ascii"
    },
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  -- ============================================================
  -- INDENT-BLANKLINE (ibl) - Indent guides + scope highlighting
  -- ============================================================
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = function()
      local enabled = vim.g.indent_guides ~= false
      return {
        enabled = enabled,
        indent = {
          char = "│",
          tab_char = "│",
          highlight = { "IblIndent", "IblIndent2", "IblIndent3" },
          smart_indent_cap = true,
        },
        scope = {
          enabled = true,
          show_start = true,
          show_end = false,
          injected_languages = true,
          highlight = { "IblScope" },
          priority = 500,
        },
        exclude = {
          filetypes = { "help", "alpha", "dashboard", "neo-tree", "Trouble", "lazy", "mason" },
          buftypes = { "terminal", "nofile", "quickfix", "prompt" },
        },
      }
    end,
    config = function(_, opts)
      require("ibl").setup(opts)
      -- Custom highlights for Monokai-flavored indent guides
      local hooks = require("ibl.hooks")
      hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
        vim.api.nvim_set_hl(0, "IblIndent", { fg = "#3b3b3b", nocombine = true })
        vim.api.nvim_set_hl(0, "IblIndent2", { fg = "#444444", nocombine = true })
        vim.api.nvim_set_hl(0, "IblIndent3", { fg = "#3b3b3b", nocombine = true })
        vim.api.nvim_set_hl(0, "IblScope", { fg = "#66d9ef", nocombine = true }) -- Tokyo Night blue
      end)
    end,
  },

  -- ============================================================
  -- RAINBOW DELIMITERS - Rainbow parentheses/brackets
  -- ============================================================
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      if vim.g.rainbow_delimiters ~= false then
        require("rainbow-delimiters.setup")({
          strategy = {
            [""] = require("rainbow-delimiters").strategy["global"],
            vim = require("rainbow-delimiters").strategy["local"],
          },
          query = {
            [""] = "rainbow-delimiters",
            lua = "rainbow-blocks",
          },
          highlight = {
            "RainbowDelimiterRed",
            "RainbowDelimiterYellow",
            "RainbowDelimiterBlue",
            "RainbowDelimiterOrange",
            "RainbowDelimiterGreen",
            "RainbowDelimiterViolet",
            "RainbowDelimiterCyan",
          },
        })
        -- Tokyo Night / Monokai rainbow colors
        vim.api.nvim_set_hl(0, "RainbowDelimiterRed", { fg = "#f92672" })
        vim.api.nvim_set_hl(0, "RainbowDelimiterYellow", { fg = "#e6db74" })
        vim.api.nvim_set_hl(0, "RainbowDelimiterBlue", { fg = "#66d9ef" })
        vim.api.nvim_set_hl(0, "RainbowDelimiterOrange", { fg = "#fd971f" })
        vim.api.nvim_set_hl(0, "RainbowDelimiterGreen", { fg = "#a6e22e" })
        vim.api.nvim_set_hl(0, "RainbowDelimiterViolet", { fg = "#ae81ff" })
        vim.api.nvim_set_hl(0, "RainbowDelimiterCyan", { fg = "#a1efe4" })
      end
    end,
  },

  -- ============================================================
  -- TODO-COMMENTS - Highlight TODO, FIX, HACK, etc.
  -- ============================================================
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      signs = true,
      sign_priority = 20,
      keywords = {
        FIX = { icon = " ", color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
        TODO = { icon = " ", color = "info" },
        HACK = { icon = " ", color = "warning" },
        WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
        PERF = { icon = " ", color = "hint", alt = { "OPTIM", "PERFORMANCE" } },
        NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
        TEST = { icon = "⏲ ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
      },
      merge_keywords = true,
      highlight = {
        multiline = true,
        pattern = [[.*<(KEYWORDS)\s*:]],
        comments_only = true,
        max_line_len = 400,
        exclude = {},
      },
      colors = {
        error = { "DiagnosticError", "ErrorMsg", "#f92672" },
        warning = { "DiagnosticWarn", "WarningMsg", "#fd971f" },
        info = { "DiagnosticInfo", "#66d9ef" },
        hint = { "DiagnosticHint", "#a6e22e" },
        default = { "Identifier", "#ae81ff" },
        test = { "Identifier", "#e6db74" },
      },
    },
    enabled = function() return vim.g.todo_comments ~= false end,
  },

  -- ============================================================
  -- COLORIZER - Show hex/RGB colors inline
  -- ============================================================
  {
    "NvChad/nvim-colorizer.lua",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      filetypes = { "*" }, -- Enable for all filetypes
      user_default_options = {
        names = false,        -- Don't highlight CSS named colors
        rgb_fn = true,        -- Highlight rgb() functions
        hsl_fn = true,        -- Highlight hsl() functions
        css = true,           -- Enable CSS features
        css_fn = true,        -- Enable CSS functions
        mode = "background",  -- "background" | "foreground" | "virtualtext"
        tailwind = true,      -- Tailwind CSS colors
        sass = { enable = true, parsers = { "css" } },
        virtualtext = "■",    -- Virtual text character
        always_update = true,
      },
      buftypes = { "*" },
    },
  },

  }