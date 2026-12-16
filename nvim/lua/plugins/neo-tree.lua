-- lua/plugins/neo-tree.lua
-- File explorer sidebar with git signs, diagnostics, and edgy.nvim integration

return {
  -- ============================================================
  -- NEO-TREE - File explorer sidebar
  -- ============================================================
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    cmd = "Neotree",
    keys = {
      { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Explorer NeoTree (Root Dir)" },
      { "<leader>E", "<cmd>Neotree toggle reveal_force_cwd<cr>", desc = "Explorer NeoTree (CWD)" },
      { "<leader>ge", "<cmd>Neotree float git_status<cr>", desc = "Git Explorer" },
      { "<leader>be", "<cmd>Neotree float buffers<cr>", desc = "Buffer Explorer" },
    },
    deactivate = function()
      vim.cmd([[Neotree close]])
    end,
    init = function()
      -- Hijack netrw
      if vim.fn.argc(-1) == 1 then
        local stat = vim.loop.fs_stat(vim.fn.argv(0))
        if stat and stat.type == "directory" then
          require("neo-tree")
        end
      end
    end,
    opts = {
      sources = { "filesystem", "buffers", "git_status" },
      open_files_do_not_replace_types = { "terminal", "Trouble", "trouble", "qf", "Outline" },
      filesystem = {
        bind_to_cwd = false,
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
          hide_hidden = false,
          never_show = { ".git", "node_modules", ".DS_Store" },
        },
      },
      window = {
        mappings = {
          ["<space>"] = "none",
          ["Y"] = {
            function(state)
              local node = state.tree:get_node()
              local path = node:get_id()
              vim.fn.setreg("+", path, "c")
              vim.notify("Copied: " .. path)
            end,
            desc = "Copy Path to Clipboard",
          },
          ["O"] = {
            function(state)
              require("lazy.util").open(state.tree:get_node().path, { system = true })
            end,
            desc = "Open with System Application",
          },
        },
      },
      default_component_configs = {
        indent = {
          with_expanders = true,
          expander_collapsed = "▶",
          expander_expanded = "▼",
          expander_highlight = "NeoTreeExpander",
        },
        icon = {
          folder_closed = " ",
          folder_open = " ",
          folder_empty = " ",
          default = " ",
          highlight = "NeoTreeFileIcon",
        },
        modified = { symbol = "●" },
        git_status = {
          symbols = {
            added = "✚",
            modified = "●",
            deleted = "✖",
            renamed = "󰁕",
            untracked = "?",
            ignored = "◌",
            unstaged = "󰄱",
            staged = "✓",
            conflict = "",
          },
        },
      },
    },
    config = function(_, opts)
      require("neo-tree").setup(opts)
      vim.api.nvim_create_autocmd("TermClose", {
        pattern = "*lazygit",
        callback = function()
          if package.loaded["neo-tree.sources.git_status"] then
            require("neo-tree.sources.git_status").refresh()
          end
        end,
      })
    end,
  },

  -- ============================================================
  -- EDGY.NVIM - Window layout management (sidebar, bottom panels)
  -- ============================================================
  {
    "folke/edgy.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>ue", function() require("edgy").toggle() end, desc = "Edgy Toggle" },
      { "<leader>uE", function() require("edgy").select() end, desc = "Edgy Select" },
    },
    opts = {
      bottom = {
        { ft = "trouble", size = { height = 0.4 }, filter = function(buf) return vim.b[buf].trouble_mode == "diagnostics" end },
        { ft = "trouble", size = { height = 0.4 }, filter = function(buf) return vim.b[buf].trouble_mode == "quickfix" end },
        { ft = "qf", title = "QuickFix" },
        { ft = "help", size = { height = 0.4 }, filter = function(buf) return vim.bo[buf].buftype == "help" end },
        { ft = "snacks_terminal", size = { height = 0.3 }, title = "Terminal" },
      },
      left = {
        { ft = "neo-tree", title = "Explorer", size = { width = 0.25 }, filter = function(buf) return vim.b[buf].neo_tree_source == "filesystem" end },
        { ft = "neo-tree", title = "Git", size = { width = 0.25 }, filter = function(buf) return vim.b[buf].neo_tree_source == "git_status" end },
        { ft = "neo-tree", title = "Buffers", size = { width = 0.25 }, filter = function(buf) return vim.b[buf].neo_tree_source == "buffers" end },
      },
      right = {
        { ft = "trouble", size = { width = 0.3 }, filter = function(buf) return vim.b[buf].trouble_mode == "lsp" end },
      },
      keys = {
        -- Increase/decrease width/height
        ["<c-Left>"] = function(win) win:resize("width", -2) end,
        ["<c-Right>"] = function(win) win:resize("width", 2) end,
        ["<c-Up>"] = function(win) win:resize("height", -2) end,
        ["<c-Down>"] = function(win) win:resize("height", 2) end,
      },
      animate = {
        enabled = function() return vim.g.animations_enabled ~= false and vim.g.window_animations ~= false end,
        duration = 150,
        easing = "out",
      },
    },
  },
}