-- Bufferline with shared Monokai palette (tokyonight only), transparent background, and snacks_layout_box offset.
local c = require("config.palette")

local monokai = {
  fill = { bg = "NONE" },
  background = { fg = c.comment, bg = "NONE" },
  buffer_visible = { fg = c.comment, bg = "NONE" },
  buffer_selected = { fg = c.text, bg = "NONE", bold = true, italic = false },

  separator = { fg = "NONE", bg = "NONE" },
  separator_visible = { fg = "NONE", bg = "NONE" },
  separator_selected = { fg = "NONE", bg = "NONE" },

  indicator_selected = { fg = c.pink, bg = "NONE" },
  modified = { fg = c.orange, bg = "NONE" },
  modified_visible = { fg = c.orange, bg = "NONE" },
  modified_selected = { fg = c.orange, bg = "NONE" },

  error = { fg = c.pink, bg = "NONE" },
  error_selected = { fg = c.pink, bg = "NONE", bold = true },
  warning = { fg = c.yellow, bg = "NONE" },
  warning_selected = { fg = c.yellow, bg = "NONE", bold = true },
  info = { fg = c.blue, bg = "NONE" },
  info_selected = { fg = c.blue, bg = "NONE", bold = true },
  hint = { fg = c.green, bg = "NONE" },
  hint_selected = { fg = c.green, bg = "NONE", bold = true },
}

return {
  "akinsho/bufferline.nvim",
  event = "VeryLazy",
  keys = {
    { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Toggle Pin" },
    { "<leader>bP", "<cmd>BufferLineGroupClose ungrouped<cr>", desc = "Delete Non-Pinned Buffers" },
    { "<leader>br", "<cmd>BufferLineCloseRight<cr>", desc = "Delete Buffers Right" },
    { "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", desc = "Delete Buffers Left" },
    { "<leader>bj", "<cmd>BufferLinePick<cr>", desc = "Pick Buffer" },
    { "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Buffer" },
    { "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
    { "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Buffer" },
    { "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
    { "[B", "<cmd>BufferLineMovePrev<cr>", desc = "Move Buffer Prev" },
    { "]B", "<cmd>BufferLineMoveNext<cr>", desc = "Move Buffer Next" },
  },
  opts = {
    options = {
      always_show_bufferline = true,
      close_command = function(n)
        local ok, snacks = pcall(require, "snacks")
        if ok and snacks.bufdelete then
          snacks.bufdelete(n)
        else
          vim.cmd("bdelete " .. n)
        end
      end,
      right_mouse_command = function(n)
        local ok, snacks = pcall(require, "snacks")
        if ok and snacks.bufdelete then
          snacks.bufdelete(n)
        else
          vim.cmd("bdelete " .. n)
        end
      end,
      separator_style = "thin",
      diagnostics = "nvim_lsp",
      show_buffer_close_icons = false,
      show_close_icon = false,
      offsets = {
        { filetype = "snacks_layout_box", text = "Explorer", highlight = "Directory", text_align = "left" },
      },
    },
    -- Monokai only under tokyonight. Other themes keep the colors bufferline derives from them.
    highlights = function()
      return (vim.g.colors_name or ""):find("^tokyonight") and vim.deepcopy(monokai) or {}
    end,
  },
}
