-- lua/plugins/dashboard.lua
-- Enhanced snacks.dashboard with Tokyo Night theme, animations, and your ASCII header

return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        enabled = true,
        preset = {
          header = [[
███████╗ █████╗ ████████╗███╗   ███╗ █████╗ ███╗   ██╗
██╔════╝██╔══██╗╚══██╔══╝████╗ ████║██╔══██╗████╗  ██║
█████╗  ███████║   ██║   ██╔████╔██║███████║██╔██╗ ██║
██╔══╝  ██╔══██║   ██║   ██║╚██╔╝██║██╔══██║██║╚██╗██║
██║     ██║  ██║   ██║   ██║ ╚═╝ ██║██║  ██║██║ ╚████║
╚═╝     ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝
          ]],
          -- Tokyo Night themed keys
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = " ", key = "s", desc = "Restore Session", section = "session" },
            { icon = " ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header", padding = 1 },
          { icon = " ", title = "Keymaps", section = "keys", indent = 2, padding = 1 },
          { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1, limit = 8 },
          { icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1, limit = 6 },
          { section = "startup", padding = 1 },
        },
        -- Animation for dashboard
        animate = {
          enabled = function() return vim.g.animations_enabled ~= false end,
          duration = 80,
          easing = "outQuad",
        },
      },
    },
  },
}