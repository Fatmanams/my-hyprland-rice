-- lua/plugins/format.lua
-- Conform.nvim: Formatting for all languages

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      { "<leader>cf", function() require("conform").format({ async = true, lsp_fallback = true }) end, desc = "Format Buffer" },
      { "<leader>cF", function() require("conform").format({ formatters = { "injected" } }) end, desc = "Format Injected" },
    },
    opts = {
      -- Format on save (toggleable)
      format_on_save = function(bufnr)
        if vim.g.autoformat == false then return end
        local disable_filetypes = { "sql", "java" }
        return {
          timeout_ms = 3000,
          lsp_fallback = not vim.tbl_contains(disable_filetypes, vim.bo[bufnr].filetype),
        }
      end,
      format_after_save = { lsp_fallback = true },

      -- Formatters by filetype
      formatters_by_ft = {
        -- Python
        python = { "ruff_format", "ruff_organize_imports" },

        -- C/C++
        c = { "clang_format" },
        cpp = { "clang_format" },
        cuda = { "clang_format" },

        -- Rust
        rust = { "rustfmt" },

        -- Go
        go = { "gofumpt", "goimports" },

        -- JavaScript/TypeScript
        javascript = { "prettier" },
        typescript = { "prettier" },
        javascriptreact = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        graphql = { "prettier" },

        -- Lua
        lua = { "stylua" },

        -- Shell
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        fish = { "fish_indent" },

        -- Docker
        dockerfile = { "prettier" },

        -- SQL
        sql = { "sqlfluff" },

        -- Others
        ["*"] = { "trim_whitespace", "trim_newlines" },
        ["_"] = { "trim_whitespace" },
      },

      -- Formatter configurations
      formatters = {
        -- clang-format
        clang_format = {
          prepend_args = { "--style=file", "--fallback-style=LLVM" },
        },

        -- ruff
        ruff_format = {
          prepend_args = { "--line-length=100" },
        },
        ruff_organize_imports = {
          prepend_args = { "--select=I" },
        },

        -- prettier
        prettier = {
          prepend_args = { "--single-quote", "--trailing-comma=es5", "--print-width=100" },
        },

        -- stylua
        stylua = {
          prepend_args = { "--indent-type=Spaces", "--indent-width=2", "--column-width=100" },
        },

        -- shfmt
        shfmt = {
          prepend_args = { "-i", "2", "-ci", "-sr" },
        },

        -- gofumpt
        gofumpt = {
          command = "gofumpt",
        },

        -- goimports
        goimports = {
          command = "goimports",
        },
      },
    },
    config = function(_, opts)
      require("conform").setup(opts)

      -- Toggle autoformat
      vim.api.nvim_create_user_command("FormatToggle", function()
        vim.g.autoformat = not vim.g.autoformat
        vim.notify("Autoformat: " .. (vim.g.autoformat and "ON" or "OFF"))
      end, { desc = "Toggle autoformat on save" })
    end,
  },
}