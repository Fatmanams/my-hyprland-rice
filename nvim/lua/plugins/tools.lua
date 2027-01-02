-- Extra tools: yazi file manager, grug-far search/replace, and iron.nvim Python REPL.
return {
  -- Terminal file manager (does not replace snacks.explorer for directories)
  {
    "mikavilpas/yazi.nvim",
    tag = "v14.0.2",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "Yazi", "Yazi cwd", "Yazi toggle" },
    keys = {
      { "<leader>fy", "<cmd>Yazi<cr>", mode = { "n", "x" }, desc = "Open Yazi at Current File" },
    },
    ---@type YaziConfig | {}
    opts = {
      open_for_directories = false,
      keymaps = {
        show_help = "<f1>",
      },
    },
  },

  -- Project-wide search and replace
  {
    "MagicDuck/grug-far.nvim",
    tag = "1.6.80",
    cmd = { "GrugFar", "GrugFarWithin" },
    keys = {
      {
        "<leader>sR",
        function()
          require("grug-far").open({ transient = true })
        end,
        mode = { "n", "x" },
        desc = "Search and Replace (grug-far)",
      },
    },
    opts = {},
  },

  -- Interactive REPL (configured for Python 3 with bracketed paste)
  {
    "Vigemus/iron.nvim",
    cmd = { "IronRepl", "IronRestart", "IronFocus", "IronHide" },
    keys = {
      { "<leader>ii", "<cmd>IronRepl<cr>", desc = "Toggle REPL" },
      {
        "<leader>il",
        function()
          require("iron.core").send_line()
        end,
        desc = "REPL Send Line",
      },
      {
        "<leader>is",
        function()
          require("iron.core").visual_send()
        end,
        mode = "x",
        desc = "REPL Send Selection",
      },
      {
        "<leader>if",
        function()
          require("iron.core").send_file()
        end,
        desc = "REPL Send File",
      },
      {
        "<leader>iq",
        function()
          require("iron.core").close_repl()
        end,
        desc = "REPL Quit",
      },
    },
    opts = function()
      local common = require("iron.fts.common")
      local view = require("iron.view")
      return {
        config = {
          scratch_repl = true,
          repl_definition = {
            python = {
              command = { "python3" },
              format = common.bracketed_paste_python,
              block_dividers = { "# %%", "#%%" },
              env = { PYTHON_BASIC_REPL = "1" },
            },
          },
          repl_open_cmd = view.split.vertical.botright("40%"),
        },
        keymaps = {},
        highlight = { italic = true },
        ignore_blank_lines = true,
      }
    end,
    config = function(_, opts)
      require("iron.core").setup(opts)
    end,
  },
}
