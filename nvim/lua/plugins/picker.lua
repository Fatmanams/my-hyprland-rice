-- lua/plugins/picker.lua
-- Snacks.picker for fuzzy finding (files, grep, LSP, diagnostics, etc.)

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        enabled = true,
        -- Layout configuration
        layout = {
          cycle = true,
          preset = "dropdown",
        },
        layouts = {
          dropdown = {
            layout = {
              box = "vertical",
              backdrop = false,
              row = -1,
              width = 0.8,
              height = 0.6,
              border = "rounded",
              title = " {title} {live} {flags}",
              title_pos = "center",
              { win = "input", height = 1, border = "bottom" },
              { win = "list", border = "none" },
              { win = "preview", title = "{preview}", height = 0.4, border = "top" },
            },
          },
          sidebar = {
            layout = {
              box = "horizontal",
              backdrop = false,
              width = 0.4,
              min_width = 120,
              height = 0.9,
              border = "none",
              { win = "input", height = 1, border = "bottom", title = " {title} {live} {flags}", title_pos = "center" },
              { win = "list", border = "none" },
              { win = "preview", title = "{preview}", width = 0.6, border = "left" },
            },
          },
        },
        -- Sources
        sources = {
          files = {
            layout = { preset = "dropdown" },
            hidden = true,
            ignored = true,
            follow = true,
          },
          grep = {
            layout = { preset = "dropdown" },
            hidden = true,
            ignored = true,
          },
          buffers = {
            layout = { preset = "dropdown" },
            sort_lastused = true,
          },
          recent = {
            layout = { preset = "dropdown" },
          },
          lsp_symbols = {
            layout = { preset = "sidebar" },
            tree = true,
          },
          lsp_references = {
            layout = { preset = "sidebar" },
            include_declaration = false,
          },
          diagnostics = {
            layout = { preset = "dropdown" },
          },
          commands = {
            layout = { preset = "dropdown" },
          },
          keymaps = {
            layout = { preset = "dropdown" },
          },
          help = {
            layout = { preset = "dropdown" },
          },
          man = {
            layout = { preset = "dropdown" },
          },
          colors = {
            layout = { preset = "dropdown" },
          },
        },
        -- Matcher
        matcher = {
          fuzzy = true,
          smartcase = true,
          ignorecase = true,
          sort_empty = false,
          filename_bonus = true,
          file_pos = true,
        },
        -- Preview
        previewers = {
          git = {
            native = true,
          },
        },
        -- Icons
        icons = {
          files = { enabled = true },
          keymaps = { enabled = true },
          tree = { enabled = true },
          git = { enabled = true },
          diagnostics = { enabled = true },
        },
        -- Win options
        win = {
          input = {
            keys = {
              ["<Esc>"] = { "close", mode = { "n", "i" } },
              ["<C-c>"] = { "close", mode = { "n", "i" } },
              ["<CR>"] = { "confirm", mode = { "n", "i" } },
              ["<C-j>"] = { "list_down", mode = { "n", "i" } },
              ["<C-k>"] = { "list_up", mode = { "n", "i" } },
              ["<C-n>"] = { "list_down", mode = { "n", "i" } },
              ["<C-p>"] = { "list_up", mode = { "n", "i" } },
              ["<C-u>"] = { "preview_scroll_up", mode = { "n", "i" } },
              ["<C-d>"] = { "preview_scroll_down", mode = { "n", "i" } },
              ["<C-f>"] = { "preview_scroll_up", mode = { "n", "i" } },
              ["<C-b>"] = { "preview_scroll_down", mode = { "n", "i" } },
              ["<Tab>"] = { "list_down", mode = { "n", "i" } },
              ["<S-Tab>"] = { "list_up", mode = { "n", "i" } },
            },
          },
          list = {
            keys = {
              ["<Esc>"] = "close",
              ["<CR>"] = "confirm",
              ["<C-j>"] = "list_down",
              ["<C-k>"] = "list_up",
              ["<C-n>"] = "list_down",
              ["<C-p>"] = "list_up",
              ["<C-u>"] = "preview_scroll_up",
              ["<C-d>"] = "preview_scroll_down",
              ["<Tab>"] = "list_down",
              ["<S-Tab>"] = "list_up",
            },
          },
          preview = {
            keys = {
              ["<Esc>"] = "close",
              ["<C-u>"] = "preview_scroll_up",
              ["<C-d>"] = "preview_scroll_down",
            },
          },
        },
      },
    },
    keys = {
      -- File finding
      { "<leader><leader>", function() Snacks.picker.files() end, desc = "Find Files" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find Files" },
      { "<leader>fF", function() Snacks.picker.files({ hidden = true, ignored = true }) end, desc = "Find All Files" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent Files" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      -- Grep
      { "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep" },
      { "<leader>fG", function() Snacks.picker.grep({ hidden = true, ignored = true }) end, desc = "Grep All" },
      { "<leader>fw", function() Snacks.picker.grep_word() end, desc = "Grep Word Under Cursor", mode = { "n", "x" } },
      -- LSP
      { "<leader>fs", function() Snacks.picker.lsp_symbols() end, desc = "LSP Symbols" },
      { "<leader>fS", function() Snacks.picker.lsp_workspace_symbols() end, desc = "LSP Workspace Symbols" },
      { "gr", function() Snacks.picker.lsp_references() end, desc = "References" },
      { "gd", function() Snacks.picker.lsp_definitions() end, desc = "Definitions" },
      { "gD", function() Snacks.picker.lsp_declarations() end, desc = "Declarations" },
      { "gt", function() Snacks.picker.lsp_type_definitions() end, desc = "Type Definitions" },
      { "gi", function() Snacks.picker.lsp_implementations() end, desc = "Implementations" },
      -- Diagnostics
      { "<leader>fd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
      { "<leader>fD", function() Snacks.picker.diagnostics({ bufnr = 0 }) end, desc = "Buffer Diagnostics" },
      -- Git
      { "<leader>gc", function() Snacks.picker.git_log() end, desc = "Git Log" },
      { "<leader>gC", function() Snacks.picker.git_log_line() end, desc = "Git Log Line" },
      { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git Status" },
      { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Git Branches" },
      -- Other
      { "<leader>fc", function() Snacks.picker.commands() end, desc = "Commands" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Help Pages" },
      { "<leader>fm", function() Snacks.picker.man() end, desc = "Man Pages" },
      { "<leader>fC", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
      -- Search in config
      { "<leader>fn", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Neovim Config" },
    },
  },
}