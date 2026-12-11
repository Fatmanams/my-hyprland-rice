-- Bufferline with Monokai colors on a transparent background
local c = {
  pink = "#f92672",
  orange = "#fd971f",
  yellow = "#e6db74",
  green = "#a6e22e",
  blue = "#66d9ef",
  comment = "#75715e",
  text = "#f8f8f2",
}

return {
  "akinsho/bufferline.nvim",
  opts = {
    options = {
      always_show_bufferline = true, -- LazyVim default is false
      separator_style = "thin", -- "slant" | "thick" | "thin" | "padded_slant"
      diagnostics = "nvim_lsp",
      show_buffer_close_icons = false,
      show_close_icon = false,
      offsets = {
        { filetype = "neo-tree", text = "Explorer", highlight = "Directory", text_align = "left" },
      },
    },
    highlights = {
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
    },
  },
}
