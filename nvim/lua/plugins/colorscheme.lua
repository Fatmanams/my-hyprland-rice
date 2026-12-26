-- Theme config: automatically follows Omarchy's theme changer (Omarchy 3 & 4)
-- without importing LazyVim, and falls back to tokyonight-night + Monokai outside Omarchy.
-- Shared Monokai palette lives in lua/config/palette.lua; transparency uses lua/config/toggles.lua.
local c = require("config.palette")
local omarchy = require("config.omarchy")
local toggles = require("config.toggles")

local function build_tokyonight_opts(transparent)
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

local function apply_fallback()
  local ok, tokyonight = pcall(require, "tokyonight")
  if ok then
    tokyonight.setup(build_tokyonight_opts(toggles.transparent))
    vim.cmd.colorscheme("tokyonight-night")
  end
end

local omarchy_specs, omarchy_scheme, omarchy_path = omarchy.load_spec()
local has_omarchy_theme = omarchy_path ~= nil and omarchy_scheme ~= nil and omarchy_scheme ~= "tokyonight"

local specs = {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    init = function()
      -- Keep transparency synced whenever Omarchy applies a colorscheme
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("user_theme_transparency", { clear = true }),
        callback = function()
          omarchy.apply_transparency(toggles.transparent)
        end,
      })
    end,
    config = function()
      local tokyonight = require("tokyonight")
      tokyonight.setup(build_tokyonight_opts(toggles.transparent))

      if has_omarchy_theme then
        local ok = pcall(vim.cmd.colorscheme, omarchy_scheme)
        if not ok then
          vim.cmd.colorscheme("tokyonight-night")
        else
          omarchy.apply_transparency(toggles.transparent)
        end
      else
        vim.cmd.colorscheme("tokyonight-night")
      end

      -- Keep <leader>uT working without clobbering Monokai or the active Omarchy theme
      toggles.on_transparency = function(transparent)
        local current = vim.g.colors_name
        if current == "tokyonight-night" or not current then
          tokyonight.setup(build_tokyonight_opts(transparent))
          vim.cmd.colorscheme("tokyonight-night")
        else
          pcall(vim.cmd.colorscheme, current)
          omarchy.apply_transparency(transparent)
        end
      end

      -- Passively follow Omarchy's theme changer whenever it swaps current/theme
      omarchy.start_watcher(apply_fallback)
    end,
  },
}

-- Keep Omarchy 4's generated theme engine (aether.nvim v3) ready on Omarchy machines
if omarchy.is_present() then
  table.insert(specs, {
    "omacom/aether.nvim",
    branch = "v3",
    name = "aether",
    lazy = true,
  })
end

-- Load Omarchy's active theme plugin spec(s) above priority 1000 (LazyVim stripped)
if has_omarchy_theme then
  for _, entry in ipairs(omarchy_specs) do
    table.insert(specs, entry)
  end
end

return specs
