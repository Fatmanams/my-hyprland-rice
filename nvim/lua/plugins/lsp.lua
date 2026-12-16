-- lua/plugins/lsp.lua
-- LSP configuration for all languages: Python, C/C++, Rust, Go, JS/TS, Lua

return {
  -- ============================================================
  -- NVIM-LSPCONFIG - LSP server configurations
  -- ============================================================
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp", -- Capabilities for blink.cmp
      "b0o/SchemaStore.nvim", -- JSON schemas
    },
    opts = {
      -- Server configurations
      servers = {
        -- Python
        pyright = {
          settings = {
            python = {
              analysis = {
                typeCheckingMode = "basic",
                autoImportCompletions = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "workspace",
              },
            },
          },
        },
        ruff = {
          init_options = {
            settings = {
              args = {},
            },
          },
        },

        -- C/C++
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
          },
          init_options = {
            clangdFileStatus = true,
            usePlaceholders = true,
            completeUnimported = true,
            semanticHighlighting = true,
          },
        },

        -- Rust
        rust_analyzer = {
          settings = {
            ["rust-analyzer"] = {
              cargo = { allFeatures = true },
              checkOnSave = { command = "clippy" },
              procMacro = { enable = true },
              inlayHints = {
                bindingModeHints = { enable = true },
                chainingHints = { enable = true },
                closingBraceHints = { enable = true },
                closureReturnTypeHints = { enable = true },
                lifetimeElisionHints = { enable = true },
                parameterHints = { enable = true },
                reborrowHints = { enable = true },
                typeHints = { enable = true },
              },
            },
          },
        },

        -- Go
        gopls = {
          settings = {
            gopls = {
              analyses = { unusedparams = true, shadow = true },
              staticcheck = true,
              gofumpt = true,
              usePlaceholders = true,
              completeUnimported = true,
              hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
              },
            },
          },
        },

        -- JavaScript/TypeScript
        vtsls = {
          settings = {
            vtsls = {
              enableMoveToFileCodeAction = true,
              autoUseWorkspaceTsdk = true,
              experimental = {
                completion = { enableServerSideFuzzyMatch = true },
              },
            },
            typescript = {
              updateImportsOnFileMove = { enabled = "always" },
              suggest = { completeFunctionCalls = true },
              inlayHints = {
                enumMemberValues = { enabled = true },
                functionLikeReturnTypes = { enabled = true },
                parameterNames = { enabled = "literals" },
                parameterTypes = { enabled = true },
                propertyDeclarationTypes = { enabled = true },
                variableTypes = { enabled = false },
              },
            },
          },
        },

        -- Lua
        lua_ls = {
          settings = {
            Lua = {
              workspace = { checkThirdParty = false },
              telemetry = { enable = false },
              hint = { enable = true, arrayIndex = "Auto" },
              diagnostics = { globals = { "vim" } },
            },
          },
        },

        -- JSON
        jsonls = {
          settings = {
            json = {
              schemas = pcall(require, "schemastore") and require("schemastore").json.schemas() or {},
              validate = { enable = true },
            },
          },
        },

        -- YAML
        yamlls = {
          settings = {
            yaml = {
              schemaStore = { enable = true, url = "https://www.schemastore.org/api/json/catalog.json" },
              validate = true,
              completion = true,
            },
          },
        },

        -- Docker
        dockerls = {},
        docker_compose_language_service = {},

        -- Bash
        bashls = {},
      },

      -- Setup handlers
      setup = {
        -- Rust: use rustaceanvim instead
        rust_analyzer = function() return true end,
      },
    },
    config = function(_, opts)
      -- Setup capabilities for blink.cmp
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = vim.tbl_deep_extend("force", capabilities, require("blink.cmp").get_lsp_capabilities())

      -- Setup servers via mason-lspconfig
      require("mason-lspconfig").setup({
        ensure_installed = vim.tbl_keys(opts.servers),
        automatic_installation = true,
      })

      -- Configure each server
      for server, config in pairs(opts.servers) do
        config.capabilities = capabilities
        if opts.setup[server] then
          if opts.setup[server](server, config) then return end
        end
        require("lspconfig")[server].setup(config)
      end

      -- Global LSP keymaps
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", {}),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          local bufnr = args.buf

          -- Keymaps (only set if not already mapped)
          local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = bufnr, desc = "LSP: " .. desc, silent = true })
          end

          map("K", vim.lsp.buf.hover, "Hover Documentation")
          map("gK", vim.lsp.buf.signature_help, "Signature Help")
          map("gd", function() Snacks.picker.lsp_definitions() end, "Goto Definition")
          map("gD", function() Snacks.picker.lsp_declarations() end, "Goto Declaration")
          map("gr", function() Snacks.picker.lsp_references() end, "References")
          map("gi", function() Snacks.picker.lsp_implementations() end, "Implementations")
          map("gt", function() Snacks.picker.lsp_type_definitions() end, "Type Definitions")
          map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
          map("<leader>cr", vim.lsp.buf.rename, "Rename")
          map("<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "Format")
          map("<leader>cl", vim.lsp.codelens.run, "Code Lens")
          map("[d", function() vim.diagnostic.goto_prev({ severity = { min = vim.diagnostic.severity.WARN } }) end, "Prev Diagnostic")
          map("]d", function() vim.diagnostic.goto_next({ severity = { min = vim.diagnostic.severity.WARN } }) end, "Next Diagnostic")
          map("[e", function() vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.ERROR }) end, "Prev Error")
          map("]e", function() vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR }) end, "Next Error")

          -- Inlay hints toggle
          if client.server_capabilities.inlayHintProvider then
            map("<leader>uh", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
            end, "Toggle Inlay Hints")
          end
        end,
      })

      -- Diagnostics configuration
      vim.diagnostic.config({
        underline = true,
        update_in_insert = false,
        virtual_text = {
          spacing = 4,
          source = "if_many",
          prefix = "●",
        },
        severity_sort = true,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = " ",
            [vim.diagnostic.severity.INFO] = " ",
          },
        },
        float = {
          border = "rounded",
          source = "if_many",
          header = "",
          prefix = "",
        },
      })
    end,
  },

  -- ============================================================
  -- MASON - LSP/DAP/Linter/Formatter installer
  -- ============================================================
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason" } },
    opts = {
      ensure_installed = {
        -- LSP
        "pyright", "ruff", "clangd", "rust-analyzer", "gopls", "vtsls", "lua-language-server",
        "json-lsp", "yaml-language-server", "dockerfile-language-server", "docker-compose-language-service", "bash-language-server",
        -- Formatters
        "ruff", "clang-format", "rustfmt", "gofumpt", "goimports", "prettier", "stylua", "shfmt",
        -- Linters
        "ruff", "clang-tidy", "golangci-lint", "eslint_d", "selene", "shellcheck",
        -- Debug
        "debugpy", "codelldb", "delve",
      },
      ui = { border = "rounded" },
    },
  },

  -- ============================================================
  -- RUSTACEANVIM - Better Rust experience
  -- ============================================================
  {
    "mrcjkb/rustaceanvim",
    version = "^5",
    ft = { "rust" },
    opts = {
      server = {
        on_attach = function(_, bufnr)
          vim.keymap.set("n", "<leader>cR", function() vim.cmd.RustLsp("runnables") end, { buffer = bufnr, desc = "Rust Runnables" })
          vim.keymap.set("n", "<leader>ct", function() vim.cmd.RustLsp("testables") end, { buffer = bufnr, desc = "Rust Testables" })
          vim.keymap.set("n", "<leader>ce", function() vim.cmd.RustLsp("expandMacro") end, { buffer = bufnr, desc = "Rust Expand Macro" })
          vim.keymap.set("n", "<leader>cC", function() vim.cmd.RustLsp("openCargo") end, { buffer = bufnr, desc = "Rust Open Cargo.toml" })
        end,
        default_settings = {
          ["rust-analyzer"] = {
            cargo = { allFeatures = true },
            checkOnSave = { command = "clippy" },
          },
        },
      },
      tools = {
        hover_actions = { auto_focus = true },
        inlay_hints = { auto = true },
      },
    },
  },

  -- ============================================================
  -- LAZYDEV.NVIM - Lua development for Neovim config
  -- ============================================================
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },

  -- ============================================================
  -- FIDGET.NVIM - LSP progress notifications
  -- ============================================================
  {
    "j-hui/fidget.nvim",
    event = "LspAttach",
    opts = {
      progress = {
        display = {
          done_icon = "✓",
          progress_icon = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
        },
      },
      notification = {
        window = { border = "rounded", winblend = 0 },
      },
    },
  },

  -- ============================================================
  -- TINY-INLINE-DIAGNOSTIC - Cleaner inline diagnostics
  -- ============================================================
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach",
    priority = 1000,
    config = function()
      require("tiny-inline-diagnostic").setup({
        preset = "modern",
        transparent_bg = vim.g.transparency_mode ~= "none",
        hi = {
          error = "DiagnosticError",
          warn = "DiagnosticWarn",
          info = "DiagnosticInfo",
          hint = "DiagnosticHint",
          arrow = "NonText",
          background = "CursorLine",
          mixing_color = "None",
        },
        options = {
          show_source = true,
          use_icons_from_diagnostic = true,
          add_messages = true,
          throttle = 20,
          softwrap = 30,
          multilines = {
            enabled = true,
            always_show = true,
          },
          show_all_diags_on_cursorline = true,
          enable_on_insert = false,
          enable_on_select = false,
          overflow = { mode = "wrap" },
          format = nil,
          break_line = { enabled = false, after = 30 },
          virt_texts = { priority = 2048 },
        },
      })
      vim.diagnostic.config({ virtual_text = false }) -- Disable default virtual text
    end,
  },
}