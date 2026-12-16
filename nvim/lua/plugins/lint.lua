-- lua/plugins/lint.lua
-- nvim-lint: Linting for all languages

return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    opts = {
      -- Linters by filetype
      linters_by_ft = {
        -- Python
        python = { "ruff" },

        -- C/C++
        c = { "clang_tidy" },
        cpp = { "clang_tidy" },

        -- Go
        go = { "golangcilint" },

        -- JavaScript/TypeScript
        javascript = { "eslint_d" },
        typescript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescriptreact = { "eslint_d" },

        -- Lua
        lua = { "selene" },

        -- Shell
        sh = { "shellcheck" },
        bash = { "shellcheck" },
        zsh = { "shellcheck" },

        -- Docker
        dockerfile = { "hadolint" },

        -- SQL
        sql = { "sqlfluff" },
      },

      -- Linter configurations
      linters = {
        -- clang-tidy
        clang_tidy = {
          args = {
            "--checks=*,-google-readability-todo,-llvm-header-guard,-cppcoreguidelines-avoid-magic-numbers,-cppcoreguidelines-avoid-do-while,-cert-err58-cpp",
            "--format-style=file",
          },
        },

        -- golangci-lint
        golangcilint = {
          args = { "run", "--out-format=json", "--issues-exit-code=0" },
        },

        -- eslint_d
        eslint_d = {
          condition = function(ctx)
            return vim.fs.find({ ".eslintrc", ".eslintrc.js", ".eslintrc.json", "eslint.config.js" }, { path = ctx.filename, upward = true })[1]
          end,
        },

        -- selene
        selene = {
          condition = function(ctx)
            return vim.fs.find({ "selene.toml" }, { path = ctx.filename, upward = true })[1]
          end,
        },

        -- ruff (already configured via LSP)
        ruff = {
          condition = function(ctx)
            return vim.fs.find({ "pyproject.toml", "ruff.toml", ".ruff.toml" }, { path = ctx.filename, upward = true })[1]
          end,
        },
      },
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft
      for name, config in pairs(opts.linters) do
        lint.linters[name] = vim.tbl_deep_extend("force", lint.linters[name] or {}, config)
      end

      -- Auto-lint on save and text change
      local lint_augroup = vim.api.nvim_create_augroup("nvim-lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        group = lint_augroup,
        callback = function()
          lint.try_lint()
        end,
      })

      -- Manual lint keymap
      vim.keymap.set("n", "<leader>cl", function() lint.try_lint() end, { desc = "Lint Buffer" })
    end,
  },
}