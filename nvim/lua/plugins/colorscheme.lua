-- Syntax-only Monokai colors on top of tokyonight (UI stays untouched)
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
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      on_highlights = function(hl, _)
        -- comments
        hl.Comment = { fg = c.comment, italic = true }
        hl["@comment"] = { fg = c.comment, italic = true }

        -- keywords, operators, tags
        hl.Keyword = { fg = c.pink }
        hl["@keyword"] = { fg = c.pink }
        hl["@keyword.function"] = { fg = c.pink }
        hl["@keyword.return"] = { fg = c.pink }
        hl["@keyword.import"] = { fg = c.pink }
        hl["@operator"] = { fg = c.pink }
        hl["@tag"] = { fg = c.pink }

        -- strings
        hl.String = { fg = c.yellow }
        hl["@string"] = { fg = c.yellow }

        -- functions, methods, macros
        hl.Function = { fg = c.green }
        hl["@function"] = { fg = c.green }
        hl["@function.call"] = { fg = c.green }
        hl["@function.method"] = { fg = c.green }
        hl["@function.method.call"] = { fg = c.green }
        hl["@function.macro"] = { fg = c.green }
        hl["@constructor"] = { fg = c.green }
        hl["@attribute"] = { fg = c.green }

        -- types
        hl.Type = { fg = c.blue, italic = true }
        hl["@type"] = { fg = c.blue, italic = true }
        hl["@type.builtin"] = { fg = c.blue, italic = true }

        -- numbers and constants
        hl.Number = { fg = c.purple }
        hl["@number"] = { fg = c.purple }
        hl["@boolean"] = { fg = c.purple }
        hl["@constant"] = { fg = c.purple }
        hl["@constant.builtin"] = { fg = c.purple }

        -- variables, parameters, properties
        hl["@variable"] = { fg = c.text }
        hl["@variable.builtin"] = { fg = c.orange, italic = true } -- self, this
        hl["@variable.parameter"] = { fg = c.orange, italic = true }
        hl["@property"] = { fg = c.text }

        -- LSP semantic tokens follow the same colors (clangd / rust-analyzer would override otherwise)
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
      end,
    },
  },

  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "tokyonight" },
  },
}
