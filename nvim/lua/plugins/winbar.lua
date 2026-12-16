-- lua/plugins/winbar.lua
-- Winbar/breadcrumbs using dropbar.nvim (better than snacks.winbar for this)

return {
  -- ============================================================
  -- DROPBAR.NVIM - Winbar with breadcrumbs (LSP symbols, treesitter)
  -- ============================================================
  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    enabled = function() return vim.g.winbar_enabled ~= false end,
    opts = {
      bar = {
        enable = function(buf, win, _)
          -- Disable for certain filetypes/buftypes
          local ft = vim.bo[buf].filetype
          local bt = vim.bo[buf].buftype
          if bt ~= "" then return false end
          if vim.tbl_contains({ "help", "dashboard", "lazy", "mason", "neo-tree", "Trouble", "qf" }, ft) then return false end
          return true
        end,
        sources = function(buf, _)
          local sources = require("dropbar.sources")
          return {
            sources.path,
            sources.lsp,
            sources.treesitter,
          }
        end,
        padding = { left = 1, right = 1 },
        pick = {
          pivots = "abcdefghijklmnopqrstuvwxyz",
        },
        truncate = true,
      },
      icons = {
        kinds = {
          use_devicons = true,
          symbols = {
            Array = " ",
            Boolean = " ",
            Class = " ",
            Constant = " ",
            Constructor = " ",
            Enum = " ",
            EnumMember = " ",
            Event = " ",
            Field = " ",
            File = " ",
            Function = " ",
            Interface = " ",
            Key = " ",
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
            TypeParameter = " ",
            Variable = " ",
          },
        },
        ui = {
          bar = {
            separator = " ",
            extends = "…",
          },
          menu = {
            separator = " ",
            indicator = "▶",
          },
        },
      },
      sources = {
        path = {
          relative_to_cwd = true,
        },
        lsp = {
          -- Request LSP symbols
          request = {
            timeout = 500,
            interval = 100,
          },
        },
        treesitter = {
          -- Treesitter symbols
          max_depth = 5,
        },
      },
    },
    keys = {
      { "<leader>;", function() require("dropbar.api").pick() end, desc = "Pick from winbar" },
      { "[;", function() require("dropbar.api").goto_context_start() end, desc = "Go to context start" },
      { "];", function() require("dropbar.api").select_next_context() end, desc = "Select next context" },
    },
  },

  -- ============================================================
  -- NAVIC - LSP breadcrumbs (also shows in lualine)
  -- ============================================================
  {
    "SmiteshP/nvim-navic",
    lazy = true,
    opts = {
      lsp = { auto_attach = true },
      highlight = true,
      separator = " ",
      depth_limit = 5,
      icons = {
        File = " ",
        Module = " ",
        Namespace = " ",
        Package = " ",
        Class = " ",
        Method = " ",
        Property = " ",
        Field = " ",
        Constructor = " ",
        Enum = " ",
        Interface = " ",
        Function = " ",
        Variable = " ",
        Constant = " ",
        String = " ",
        Number = " ",
        Boolean = " ",
        Array = " ",
        Object = " ",
        Key = " ",
        Null = " ",
        EnumMember = " ",
        Struct = " ",
        Event = " ",
        Operator = " ",
        TypeParameter = " ",
      },
    },
  },
}