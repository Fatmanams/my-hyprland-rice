-- lua/plugins/bufferline.lua
-- Bufferline with Tokyo Night integration (replaces Monokai hardcoded colors)

return {
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", desc = "Toggle Pin" },
      { "<leader>bP", "<Cmd>BufferLineGroupClose ungrouped<CR>", desc = "Delete Non-Pinned" },
      { "<leader>bo", "<Cmd>BufferLineCloseOthers<CR>", desc = "Delete Other Buffers" },
      { "<leader>br", "<Cmd>BufferLineCloseRight<CR>", desc = "Delete Buffers to the Right" },
      { "<leader>bl", "<Cmd>BufferLineCloseLeft<CR>", desc = "Delete Buffers to the Left" },
      { "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Buffer" },
      { "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
      { "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Buffer" },
      { "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
      { "[B", "<cmd>BufferLineMovePrev<cr>", desc = "Move Buffer Prev" },
      { "]B", "<cmd>BufferLineMoveNext<cr>", desc = "Move Buffer Next" },
    },
    opts = function()
      -- Get Tokyo Night colors dynamically
      local colors = require("tokyonight.colors").setup()
      local c = {
        pink = "#f92672",
        orange = "#fd971f",
        yellow = "#e6db74",
        green = "#a6e22e",
        blue = "#66d9ef",
        purple = "#ae81ff",
        comment = "#75715e",
        text = "#f8f8f2",
        bg = colors.bg,
        bg_dark = colors.bg_dark,
        bg_highlight = colors.bg_highlight,
        fg = colors.fg,
        fg_gutter = colors.fg_gutter,
      }

      -- Transparency mode
      local transparent = vim.g.transparency_enabled ~= false and vim.g.transparency_mode ~= "none"

      return {
        options = {
          always_show_bufferline = true,
          separator_style = "thin", -- "slant" | "thick" | "thin" | "padded_slant"
          diagnostics = "nvim_lsp",
          diagnostics_indicator = function(count, level, _, _)
            local icon = level:match("error") and " " or level:match("warning") and " " or " "
            return " " .. icon .. count
          end,
          show_buffer_close_icons = false,
          show_close_icon = false,
          show_duplicate_prefix = true,
          persist_buffer_sort = true,
          offsets = {
            {
              filetype = "neo-tree",
              text = " Explorer",
              text_align = "left",
              separator = true,
            },
          },
          -- Animation for buffer switching
          animation = vim.g.animations_enabled ~= false,
        },
        highlights = {
          -- Background
          fill = { bg = transparent and "NONE" or c.bg_dark },
          background = { fg = c.comment, bg = transparent and "NONE" or c.bg_dark },
          buffer_visible = { fg = c.comment, bg = transparent and "NONE" or c.bg_dark },
          buffer_selected = { fg = c.text, bg = transparent and "NONE" or c.bg_highlight, bold = true, italic = false },

          -- Separators
          separator = { fg = transparent and "NONE" or c.bg_dark, bg = transparent and "NONE" or c.bg_dark },
          separator_visible = { fg = transparent and "NONE" or c.bg_dark, bg = transparent and "NONE" or c.bg_dark },
          separator_selected = { fg = c.blue, bg = transparent and "NONE" or c.bg_highlight },

          -- Indicator (active buffer line)
          indicator_selected = { fg = c.pink, bg = transparent and "NONE" or c.bg_highlight },

          -- Modified
          modified = { fg = c.orange, bg = transparent and "NONE" or c.bg_dark },
          modified_visible = { fg = c.orange, bg = transparent and "NONE" or c.bg_dark },
          modified_selected = { fg = c.orange, bg = transparent and "NONE" or c.bg_highlight },

          -- Diagnostics
          error = { fg = c.pink, bg = transparent and "NONE" or c.bg_dark },
          error_selected = { fg = c.pink, bg = transparent and "NONE" or c.bg_highlight, bold = true },
          error_diagnostic = { fg = c.pink, bg = transparent and "NONE" or c.bg_dark },
          error_diagnostic_selected = { fg = c.pink, bg = transparent and "NONE" or c.bg_highlight },

          warning = { fg = c.yellow, bg = transparent and "NONE" or c.bg_dark },
          warning_selected = { fg = c.yellow, bg = transparent and "NONE" or c.bg_highlight, bold = true },
          warning_diagnostic = { fg = c.yellow, bg = transparent and "NONE" or c.bg_dark },
          warning_diagnostic_selected = { fg = c.yellow, bg = transparent and "NONE" or c.bg_highlight },

          info = { fg = c.blue, bg = transparent and "NONE" or c.bg_dark },
          info_selected = { fg = c.blue, bg = transparent and "NONE" or c.bg_highlight, bold = true },
          info_diagnostic = { fg = c.blue, bg = transparent and "NONE" or c.bg_dark },
          info_diagnostic_selected = { fg = c.blue, bg = transparent and "NONE" or c.bg_highlight },

          hint = { fg = c.green, bg = transparent and "NONE" or c.bg_dark },
          hint_selected = { fg = c.green, bg = transparent and "NONE" or c.bg_highlight, bold = true },
          hint_diagnostic = { fg = c.green, bg = transparent and "NONE" or c.bg_dark },
          hint_diagnostic_selected = { fg = c.green, bg = transparent and "NONE" or c.bg_highlight },

          -- Tab indicators
          tab = { fg = c.comment, bg = transparent and "NONE" or c.bg_dark },
          tab_selected = { fg = c.text, bg = transparent and "NONE" or c.bg_highlight },
          tab_close = { fg = c.pink, bg = transparent and "NONE" or c.bg_dark },
        },
      }
    end,
    config = function(_, opts)
      require("bufferline").setup(opts)
      -- Refresh highlights when transparency toggles
      vim.api.nvim_create_autocmd("User", {
        pattern = "TransparencyChanged",
        callback = function()
          require("bufferline").setup(opts)
        end,
      })
    end,
  },
}