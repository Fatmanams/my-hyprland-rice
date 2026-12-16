-- lua/plugins/animations.lua
-- Full animations: mini.animate (windows, cursor, scroll) + smear-cursor.nvim + snacks.scroll

return {
  -- ============================================================
  -- MINI.ANIMATE - Window, cursor, scroll animations
  -- ============================================================
  {
    "echasnovski/mini.animate",
    event = "VeryLazy",
    opts = function()
      if vim.g.animations_enabled == false or vim.g.window_animations == false then
        return { enable = false }
      end
      return {
        enable = true,
        -- Window open/close/resize animations
        open = {
          enable = true,
          timing = { duration = 150, easing = "out" }, -- Snappy, not floaty
        },
        close = {
          enable = true,
          timing = { duration = 100, easing = "in" },
        },
        -- Cursor movement animation
        cursor = {
          enable = vim.g.cursor_smear ~= true, -- Disable if using smear-cursor
          timing = { duration = 80, easing = "out" },
        },
        -- Scroll animation
        scroll = {
          enable = vim.g.smooth_scroll ~= false,
          timing = { duration = 120, easing = "out" },
          subscroll = { enable = true },
        },
        -- Resize animation
        resize = {
          enable = true,
          timing = { duration = 100, easing = "out" },
        },
      }
    end,
    config = function(_, opts)
      require("mini.animate").setup(opts)
    end,
  },

  -- ============================================================
  -- SMEAR-CURSOR.NVIM - Cursor smear trail (the "full" animation)
  -- ============================================================
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    enabled = function() return vim.g.animations_enabled ~= false and vim.g.cursor_smear ~= false end,
    opts = {
      -- Smear settings - snappy, not floaty
      stiffness = 0.8,        -- Higher = less trail, more responsive (0.3-0.9)
      trailing_stiffness = 0.5, -- Trail follows cursor
      distance_stop_animating = 0.5, -- Stop animating when close to target
      hide_target_hack = false,
      gamma = 1.0,            -- Color gamma correction
      smear_between_buffers = true,
      smear_between_neighbor_lines = true,
      scroll_buffer_space = true,
      legacy_computing_symbols_support = false,
      -- Smear color (uses cursor color by default)
      -- cursor_color = "#f92672", -- Optional: force Monokai pink
    },
  },

  -- ============================================================
  -- SNACKS.SCROLL - Smooth scrolling (built into snacks)
  -- ============================================================
  {
    "folke/snacks.nvim",
    opts = {
      scroll = {
        enabled = function() return vim.g.animations_enabled ~= false and vim.g.smooth_scroll ~= false end,
        animate = {
          duration = { step = 15, total = 120 }, -- Fast, snappy
          easing = "outQuad",
        },
        animate_repeat = {
          duration = { step = 5, total = 80 },
          easing = "outQuad",
        },
        filter = function()
          -- Don't animate in these contexts
          local buftype = vim.bo.buftype
          local filetype = vim.bo.filetype
          if buftype == "terminal" or buftype == "nofile" then return false end
          if filetype == "snacks_dashboard" or filetype == "lazy" or filetype == "mason" then return false end
          return true
        end,
      },
    },
  },

  -- ============================================================
  -- ANIMATION TOGGLE COMMANDS
  -- ============================================================
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>ua",
        function()
          vim.g.animations_enabled = not vim.g.animations_enabled
          local state = vim.g.animations_enabled and "ON" or "OFF"
          vim.notify("Animations: " .. state, vim.log.levels.INFO)
          -- Note: Requires restart to fully apply mini.animate enable/disable
        end,
        desc = "Toggle all animations",
      },
      {
        "<leader>uA",
        function()
          vim.g.cursor_smear = not vim.g.cursor_smear
          local state = vim.g.cursor_smear and "ON" or "OFF"
          vim.notify("Cursor Smear: " .. state, vim.log.levels.INFO)
          vim.cmd("edit") -- Refresh to apply
        end,
        desc = "Toggle cursor smear",
      },
      {
        "<leader>us",
        function()
          vim.g.smooth_scroll = not vim.g.smooth_scroll
          local state = vim.g.smooth_scroll and "ON" or "OFF"
          vim.notify("Smooth Scroll: " .. state, vim.log.levels.INFO)
        end,
        desc = "Toggle smooth scroll",
      },
      {
        "<leader>uw",
        function()
          vim.g.window_animations = not vim.g.window_animations
          local state = vim.g.window_animations and "ON" or "OFF"
          vim.notify("Window Animations: " .. state, vim.log.levels.INFO)
          vim.cmd("edit") -- Refresh mini.animate
        end,
        desc = "Toggle window animations",
      },
    },
  },
}