-- lua/plugins/learning.lua
-- Learning aids: precognition.nvim (ghost keys), hardtime.nvim (habit warnings), which-key

return {
  -- ============================================================
  -- PRECOGNITION.NVIM - Show ghost keys for motions (learning)
  -- ============================================================
  {
    "tris203/precognition.nvim",
    event = "VeryLazy",
    opts = {
      startVisible = true,
      showBlankVirtLine = true,
      highlightColor = { link = "Comment" },
      hints = {
        Caret = { text = "^", prio = 2 },
        Dollar = { text = "$", prio = 2 },
        MatchingPair = { text = "%", prio = 2 },
        Zero = { text = "0", prio = 2 },
        w = { text = "w", prio = 10 },
        b = { text = "b", prio = 10 },
        e = { text = "e", prio = 10 },
        W = { text = "W", prio = 10 },
        B = { text = "B", prio = 10 },
        E = { text = "E", prio = 10 },
        f = { text = "f", prio = 10 },
        F = { text = "F", prio = 10 },
        t = { text = "t", prio = 10 },
        T = { text = "T", prio = 10 },
        [";"] = { text = ";", prio = 10 },
        [","] = { text = ",", prio = 10 },
        ["("] = { text = "(", prio = 10 },
        [")"] = { text = ")", prio = 10 },
        ["{"] = { text = "{", prio = 10 },
        ["}"] = { text = "}", prio = 10 },
        ["["] = { text = "[", prio = 10 },
        ["]"] = { text = "]", prio = 10 },
        o = { text = "o", prio = 10 },
        O = { text = "O", prio = 10 },
        H = { text = "H", prio = 10 },
        M = { text = "M", prio = 10 },
        L = { text = "L", prio = 10 },
        gg = { text = "gg", prio = 10 },
        G = { text = "G", prio = 10 },
        ["%"] = { text = "%", prio = 10 },
        ["*"] = { text = "*", prio = 10 },
        ["#"] = { text = "#", prio = 10 },
        ["g*"] = { text = "g*", prio = 10 },
        ["g#"] = { text = "g#", prio = 10 },
        ["gd"] = { text = "gd", prio = 10 },
        ["gD"] = { text = "gD", prio = 10 },
      },
      gutterHints = {
        G = { text = "G", prio = 10 },
        gg = { text = "gg", prio = 10 },
        ["{"] = { text = "{", prio = 10 },
        ["}"] = { text = "}", prio = 10 },
      },
      disabled_fts = {
        "startify", "dashboard", "lazy", "mason", "neo-tree", "Trouble", "qf", "help",
      },
    },
    keys = {
      { "<leader>up", function() require("precognition").toggle() end, desc = "Toggle Precognition" },
      { "<leader>uP", function() require("precognition").peek() end, desc = "Peek Precognition" },
    },
  },

  -- ============================================================
  -- HARDTIME.NVIM - Warn on bad habits (hjkl, arrow keys, etc.)
  -- ============================================================
  {
    "m4xshen/hardtime.nvim",
    event = "VeryLazy",
    opts = {
      max_count = 3, -- Max repetitions before warning
      disable_mouse = false,
      hint = true, -- Show hints
      notification = true, -- Show notifications
      allow_different_key = true, -- Allow different key for same action
      disabled_keys = {
        ["<Up>"] = {}, ["<Down>"] = {}, ["<Left>"] = {}, ["<Right>"] = {},
        ["<C-U>"] = {}, ["<C-D>"] = {},
      },
      restricted_keys = {
        ["h"] = { "n", "x" }, ["j"] = { "n", "x" }, ["k"] = { "n", "x" }, ["l"] = { "n", "x" },
        ["gj"] = { "n", "x" }, ["gk"] = { "n", "x" },
        ["<CR>"] = { "n", "x" }, ["<Space>"] = { "n", "x" },
      },
      -- Custom hints for learning
      hints = {
        ["^"] = "Use 0 to go to first character",
        ["$"] = "Use $ to go to end of line",
        ["w"] = "Use w to jump to next word",
        ["b"] = "Use b to jump to previous word",
        ["e"] = "Use e to jump to end of word",
        ["gg"] = "Use gg to go to top of file",
        ["G"] = "Use G to go to bottom of file",
        ["%"] = "Use % to jump to matching bracket",
        ["*"] = "Use * to search for word under cursor",
        ["#"] = "Use # to search backwards",
        ["g*"] = "Use g* to search partial word",
        ["g#"] = "Use g# to search partial word backwards",
      },
    },
    keys = {
      { "<leader>uh", function() require("hardtime").toggle() end, desc = "Toggle Hardtime" },
    },
  },

  -- ============================================================
  -- WHICH-KEY - Show keymap hints (essential for learning)
  -- ============================================================
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix", -- "classic" | "modern" | "helix"
      delay = 200,
      filter = function(mapping)
        return mapping.desc and mapping.desc ~= ""
      end,
      spec = {
        { "<leader>c", group = "Code" },
        { "<leader>d", group = "Debug" },
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>h", group = "Hunks" },
        { "<leader>l", group = "LSP" },
        { "<leader>s", group = "Search" },
        { "<leader>t", group = "Terminal/Tab" },
        { "<leader>u", group = "UI/Toggles" },
        { "<leader>w", group = "Window" },
        { "<leader>x", group = "Diagnostics/Quickfix" },
        { "g", group = "Goto" },
        { "z", group = "Fold" },
        { "[", group = "Prev" },
        { "]", group = "Next" },
      },
      win = {
        border = "rounded",
        padding = { 1, 2 },
        title = true,
        title_pos = "center",
        wo = { winblend = 0 },
      },
      layout = {
        height = { min = 4, max = 25 },
        width = { min = 20, max = 50 },
        spacing = 3,
        align = "center",
      },
      show_help = true,
      show_keys = true,
      disable = { bt = {}, ft = { "TelescopePrompt" } },
    },
    keys = {
      { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer Keymaps" },
      { "<leader>w?", function() require("which-key").show({ global = true }) end, desc = "All Keymaps" },
    },
  },
}