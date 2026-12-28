-- Automated session management (folke/persistence.nvim).
return {
  {
    "folke/persistence.nvim",
    tag = "v3.1.0",
    event = "BufReadPre", -- only start recording when an actual file is opened
    opts = {},
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore Session",
      },
      {
        "<leader>qS",
        function()
          require("persistence").select()
        end,
        desc = "Select Session",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load({ last = true })
        end,
        desc = "Restore Last Session",
      },
    },
  },
}
