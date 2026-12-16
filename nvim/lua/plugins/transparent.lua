-- lua/plugins/transparent.lua
-- Semi-transparent floating windows only (not full editor)
-- Replaces transparent.nvim with native highlight approach

return {
  -- ============================================================
  -- SEMI-TRANSPARENT FLOATING WINDOWS
  -- ============================================================
  -- We don't need transparent.nvim plugin - use native highlights
  -- configured in colorscheme.lua + this autocmd for dynamic toggle
  {
    "folke/snacks.nvim",
    opts = {
      -- Snacks notifier respects transparency
      notifier = {
        enabled = true,
        timeout = 3000,
        width = { min = 40, max = 0.4 },
        height = { min = 1, max = 0.6 },
        margin = { top = 1, right = 1, bottom = 1 },
        padding = true,
        sort = { "level", "added" },
        level = vim.log.levels.TRACE,
        icons = {
          error = " ",
          warn = " ",
          info = " ",
          debug = " ",
          trace = " ",
        },
        keep = function(notif)
          return vim.g.notify_animations ~= false and notif.level == vim.log.levels.ERROR
        end,
        style = "compact",
        top_down = true,
        date_format = "%R",
        more_format = " ↓ %d lines ",
        refresh = 50,
      },
    },
  },

  -- ============================================================
  -- TRANSPARENCY TOGGLE COMMANDS
  -- ============================================================
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>ut",
        function()
          local mode = vim.g.transparency_mode
          if mode == "floating" then
            vim.g.transparency_mode = "none"
            vim.notify("Transparency: OFF", vim.log.levels.INFO)
          elseif mode == "none" then
            vim.g.transparency_mode = "full"
            vim.notify("Transparency: FULL", vim.log.levels.INFO)
          else
            vim.g.transparency_mode = "floating"
            vim.notify("Transparency: FLOATING ONLY", vim.log.levels.INFO)
          end
          -- Reload colorscheme to apply
          require("tokyonight").setup({
            transparent = vim.g.transparency_mode == "full",
            styles = {
              sidebars = vim.g.transparency_mode ~= "none" and "transparent" or "dark",
              floats = vim.g.transparency_mode ~= "none" and "transparent" or "dark",
            },
          })
          vim.cmd.colorscheme("tokyonight")
        end,
        desc = "Toggle transparency mode",
      },
    },
  },

  -- ============================================================
  -- AUTO-APPLY FLOATING WINDOW TRANSPARENCY ON COLORSCHEME CHANGE
  -- ============================================================
  {
    "folke/tokyonight.nvim",
    opts = {
      on_highlights = function(hl, colors)
        -- Only apply floating transparency if enabled
        if vim.g.transparency_enabled ~= false and vim.g.transparency_mode ~= "none" then
          local floating_bg = "NONE"
          hl.NormalFloat = { bg = floating_bg }
          hl.FloatBorder = { fg = colors.blue, bg = floating_bg }
          hl.FloatTitle = { fg = colors.blue, bg = floating_bg, bold = true }
          hl.Pmenu = { bg = floating_bg }
          hl.PmenuSel = { bg = colors.bg_highlight }
          hl.PmenuSbar = { bg = floating_bg }
          hl.PmenuThumb = { bg = colors.fg_gutter }
          hl.WhichKeyFloat = { bg = floating_bg }
          hl.NoicePopup = { bg = floating_bg }
          hl.NoicePopupBorder = { fg = colors.blue, bg = floating_bg }
          hl.SnacksNotifier = { bg = floating_bg }
          hl.SnacksNotifierBorder = { fg = colors.blue, bg = floating_bg }
        end
      end,
    },
  },
}