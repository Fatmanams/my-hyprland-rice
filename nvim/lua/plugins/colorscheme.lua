-- Tokyonight (night) with native transparency and Monokai syntax overrides.
-- Shared Monokai palette lives in lua/config/palette.lua; toggles.lua controls transparency.
local c = require("config.palette")
local toggles = require("config.toggles")

local function build_opts(transparent)
  return {
    style = "night",
    transparent = transparent,
    styles = {
      sidebars = transparent and "transparent" or "dark",
      floats = transparent and "transparent" or "dark",
    },
    on_highlights = function(hl, _)
      -- Comments
      hl.Comment = { fg = c.comment, italic = true }
      hl["@comment"] = { fg = c.comment, italic = true }

      -- Keywords, operators, tags
      hl.Keyword = { fg = c.pink }
      hl["@keyword"] = { fg = c.pink }
      hl["@keyword.function"] = { fg = c.pink }
      hl["@keyword.return"] = { fg = c.pink }
      hl["@keyword.import"] = { fg = c.pink }
      hl["@operator"] = { fg = c.pink }
      hl["@tag"] = { fg = c.pink }

      -- Strings
      hl.String = { fg = c.yellow }
      hl["@string"] = { fg = c.yellow }

      -- Functions, methods, macros
      hl.Function = { fg = c.green }
      hl["@function"] = { fg = c.green }
      hl["@function.call"] = { fg = c.green }
      hl["@function.method"] = { fg = c.green }
      hl["@function.method.call"] = { fg = c.green }
      hl["@function.macro"] = { fg = c.green }
      hl["@constructor"] = { fg = c.green }
      hl["@attribute"] = { fg = c.green }

      -- Types
      hl.Type = { fg = c.blue, italic = true }
      hl["@type"] = { fg = c.blue, italic = true }
      hl["@type.builtin"] = { fg = c.blue, italic = true }

      -- Numbers and constants
      hl.Number = { fg = c.purple }
      hl["@number"] = { fg = c.purple }
      hl["@boolean"] = { fg = c.purple }
      hl["@constant"] = { fg = c.purple }
      hl["@constant.builtin"] = { fg = c.purple }

      -- Variables, parameters, properties
      hl["@variable"] = { fg = c.text }
      hl["@variable.builtin"] = { fg = c.orange, italic = true }
      hl["@variable.parameter"] = { fg = c.orange, italic = true }
      hl["@property"] = { fg = c.text }

      -- Keep LSP semantic tokens aligned with Monokai (clangd / rust-analyzer)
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
  }
end

return {
  {
    "folke/tokyonight.nvim",
    lazy = false, -- load colorscheme before first draw
    priority = 1000,
    config = function()
      local tokyonight = require("tokyonight")
      tokyonight.setup(build_opts(toggles.transparent))
      vim.cmd.colorscheme("tokyonight-night")

      -- Register runtime transparency toggle without losing Monokai highlights
      toggles.on_transparency = function(transparent)
        tokyonight.setup(build_opts(transparent))
        vim.cmd.colorscheme("tokyonight-night")
      end
    end,
  },
}
