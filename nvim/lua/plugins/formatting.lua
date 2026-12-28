-- Formatting (conform.nvim) and async linting (nvim-lint).
return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "x" },
        desc = "Format Buffer",
      },
      {
        "<leader>cF",
        function()
          require("conform").format({ formatters = { "injected" }, timeout_ms = 3000 })
        end,
        mode = { "n", "x" },
        desc = "Format Injected Langs",
      },
    },
    opts = {
      default_format_opts = {
        timeout_ms = 3000,
        async = false,
        quiet = false,
        lsp_format = "fallback",
      },
      format_on_save = function(bufnr)
        if not vim.g.autoformat or vim.b[bufnr].disable_autoformat then
          return nil
        end
        return { timeout_ms = 1000, lsp_format = "fallback" }
      end,
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
        lua = { "stylua" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        rust = { "rustfmt" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        css = { "prettier" },
        html = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        markdown = { "prettier" },
        yaml = { "prettier" },
        sh = { "shfmt" },
        fish = { "fish_indent" },
      },
      formatters = {
        injected = { options = { ignore_errors = true } },
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost", "InsertLeave" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = {
        javascript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        markdown = { "markdownlint-cli2" },
      }

      -- Run only linters installed on PATH so missing tools never spam errors
      local timer = (vim.uv or vim.loop).new_timer()
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("user_nvim_lint", { clear = true }),
        callback = function()
          timer:start(
            150,
            0,
            vim.schedule_wrap(function()
              local ft = vim.bo.filetype
              local configured = lint.linters_by_ft[ft] or {}
              local avail = vim.tbl_filter(function(name)
                local spec = lint.linters[name]
                local cmd = type(spec) == "table" and spec.cmd or name
                if type(cmd) == "function" then
                  cmd = cmd()
                end
                return type(cmd) == "string" and vim.fn.executable(cmd) == 1
              end, configured)
              if #avail > 0 then
                lint.try_lint(avail)
              end
            end)
          )
        end,
      })
    end,
  },
}
