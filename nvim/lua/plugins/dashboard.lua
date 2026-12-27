-- snacks.nvim: dashboard ("FATMAN" + Nerd Font icons), explorer, picker, indent, scope, words, input, notifier, scroll.
local toggles = require("config.toggles")

return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false, -- dashboard, notifier, and scroll hooks attach early
    opts = {
      bigfile = { enabled = true },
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
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.picker.grep()" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.picker.recent()" },
            { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
            { icon = " ", key = "s", desc = "Restore Session", action = ":lua Snacks.picker.recent()" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = "󱌣 ", key = "m", desc = "Mason", action = ":Mason" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { icon = " ", title = "Keymaps", section = "keys", indent = 2, padding = 1 },
          { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
          { icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
          { section = "startup" },
        },
      },
      explorer = { enabled = true },
      image = {
        enabled = true,
        -- Omit "pdf" so lua/config/pdf.lua handles multi-page PDF buffers without conflict
        formats = {
          "png",
          "jpg",
          "jpeg",
          "gif",
          "bmp",
          "webp",
          "tiff",
          "heic",
          "avif",
          "mp4",
          "mov",
          "avi",
          "mkv",
          "webm",
          "icns",
        },
        doc = {
          enabled = true,
          inline = true, -- inline rendering in Ghostty/Kitty
          float = true, -- float fallback when inline is unsupported
        },
      },
      picker = { enabled = true },
      indent = { enabled = toggles.indent_guides },
      scope = { enabled = toggles.indent_guides },
      words = { enabled = toggles.word_highlight },
      input = { enabled = true },
      notifier = { enabled = true, timeout = 3000 },
      scroll = {
        enabled = toggles.anim("smooth_scroll"),
        animate = {
          duration = { step = 12, total = 180 }, -- snappy short smooth scroll
          easing = "linear",
        },
      },
      quickfile = { enabled = true },
    },
    keys = {
      -- Explorer sidebar
      { "<leader>e", function() Snacks.explorer() end, desc = "Explorer Sidebar" },
      { "<leader>E", function() Snacks.explorer({ cwd = vim.uv.cwd() }) end, desc = "Explorer (cwd)" },

      -- Find / Picker
      { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
      { "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep Text" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent Files" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File" },

      -- Search
      { "<leader>sg", function() Snacks.picker.grep() end, desc = "Grep" },
      { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Grep Word/Selection", mode = { "n", "x" } },
      { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
      { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { "<leader>sh", function() Snacks.picker.help() end, desc = "Help Pages" },
      { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>sC", function() Snacks.picker.commands() end, desc = "Commands" },
      { "<leader>sc", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
      { "<leader>ss", function() Snacks.picker.lsp_symbols() end, desc = "LSP Symbols" },

      -- Git
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git Log" },
      { "<leader>gf", function() Snacks.picker.git_log_file() end, desc = "Git File History" },
      { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git Status" },
      { "<leader>gb", function() Snacks.picker.git_log_line() end, desc = "Git Blame Line" },
      { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Git Browse", mode = { "n", "x" } },

      -- Notifications & terminal
      { "<leader>n", function() Snacks.picker.notifications() end, desc = "Notification History" },
      { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss Notifications" },
      { "<leader>ft", function() Snacks.terminal() end, desc = "Terminal" },
      { "<c-/>", function() Snacks.terminal.focus() end, desc = "Toggle Terminal", mode = { "n", "t" } },
      { "<c-_>", function() Snacks.terminal.focus() end, desc = "which_key_ignore", mode = { "n", "t" } },

      -- Reference jumps
      { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next Reference", mode = { "n", "t" } },
      { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev Reference", mode = { "n", "t" } },
    },
  },
}
