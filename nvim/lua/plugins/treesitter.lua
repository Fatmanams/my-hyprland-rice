-- Treesitter syntax highlighting/parsers (main branch for Neovim 0.11+) and context header.
local toggles = require("config.toggles")

local parsers = {
  "bash",
  "bibtex",
  "c",
  "cmake",
  "cpp",
  "css",
  "diff",
  "html",
  "javascript",
  "jsdoc",
  "json",
  "json5",
  "latex",
  "lua",
  "luadoc",
  "luap",
  "markdown",
  "markdown_inline",
  "ninja",
  "printf",
  "python",
  "query",
  "regex",
  "ron",
  "rst",
  "rust",
  "sql",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "xml",
  "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    version = false, -- latest commit works on Linux & Windows
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TSUpdate", "TSInstall", "TSLog", "TSUninstall" },
    build = ":TSUpdate",
    config = function()
      local ok, ts = pcall(require, "nvim-treesitter")
      if not ok or not ts.setup then
        return
      end
      ts.setup({})

      -- Enable native treesitter highlighting (skip latex so vimtex owns it)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter_start", { clear = true }),
        callback = function(ev)
          if ev.match == "latex" or ev.match == "tex" or ev.match == "plaintex" then
            return
          end
          pcall(vim.treesitter.start, ev.buf)
        end,
      })

      -- Install missing parsers interactively/on demand via :TSInstallAll
      vim.api.nvim_create_user_command("TSInstallAll", function()
        ts.install(parsers, { summary = true })
      end, { desc = "Install all configured treesitter parsers" })
    end,
  },

  -- Sticky top header showing enclosing function/class (controlled by toggles.lua)
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TSContextEnable", "TSContextDisable", "TSContextToggle" },
    opts = {
      enable = toggles.treesitter_context,
      max_lines = 3,
      mode = "cursor",
    },
    keys = {
      {
        "<leader>ut",
        function()
          toggles.toggle("treesitter_context")
          local ctx = require("treesitter-context")
          if toggles.treesitter_context then
            ctx.enable()
          else
            ctx.disable()
          end
        end,
        desc = "Toggle Treesitter Context",
      },
    },
  },
}
