-- LSP stack: lazydev.nvim, minimal mason.nvim, and native vim.lsp.config (0.11+).
local symbol_usage_fts = { python = true, c = true, cpp = true }
local symbol_usage_disabled_lsps = {
  lua_ls = true,
  vtsls = true,
  marksman = true,
  ["rust-analyzer"] = true,
}

local function lsp_on_attach(client, bufnr)
  local map = function(mode, lhs, rhs, desc, opts)
    local map_opts = vim.tbl_extend("force", { buffer = bufnr, desc = desc, silent = true }, opts or {})
    vim.keymap.set(mode, lhs, rhs, map_opts)
  end

  -- Disable Ruff hover so Pyright/Basedpyright owns type hover info
  if client.name == "ruff" then
    client.server_capabilities.hoverProvider = false
  end

  map("n", "gd", vim.lsp.buf.definition, "Goto Definition")
  map("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
  map("n", "gr", vim.lsp.buf.references, "References", { nowait = true })
  map("n", "gI", vim.lsp.buf.implementation, "Goto Implementation")
  map("n", "gy", vim.lsp.buf.type_definition, "Goto Type Definition")
  map("n", "K", vim.lsp.buf.hover, "Hover Docs")
  map("n", "gK", vim.lsp.buf.signature_help, "Signature Help")
  map("i", "<c-k>", vim.lsp.buf.signature_help, "Signature Help")
  map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
  map("n", "<leader>cr", vim.lsp.buf.rename, "Rename Symbol")
  map("n", "<leader>cA", function()
    vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
  end, "Source Action")

  -- C/C++ header/source switcher when clangd attaches
  if client.name == "clangd" then
    map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", "Switch Source/Header")
  end

  -- Inlay hints toggle (supported on 0.10+)
  if client:supports_method("textDocument/inlayHint") and vim.lsp.inlay_hint then
    map("n", "<leader>uh", function()
      local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
      vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
    end, "Toggle Inlay Hints")
  end

  -- Code lens (native LSP 0.12+/0.13) + symbol-usage.nvim toggle on <leader>cl
  if client:supports_method("textDocument/codeLens") and vim.lsp.codelens then
    vim.lsp.codelens.enable(true, { bufnr = bufnr })
  end
  map("n", "<leader>cl", function()
    local clients = vim.lsp.get_clients({ bufnr = bufnr })
    local has_codelens = false
    local su_blocked = false
    for _, c in ipairs(clients) do
      if c:supports_method("textDocument/codeLens") then
        has_codelens = true
      end
      if symbol_usage_disabled_lsps[c.name] then
        su_blocked = true
      end
    end
    local toggled = {}
    if has_codelens and vim.lsp.codelens then
      local enabled = vim.lsp.codelens.is_enabled({ bufnr = bufnr })
      vim.lsp.codelens.enable(not enabled, { bufnr = bufnr })
      table.insert(toggled, "Code lens: " .. (not enabled and "ON" or "OFF"))
    end
    if symbol_usage_fts[vim.bo[bufnr].filetype] and not su_blocked then
      local ok, su = pcall(require, "symbol-usage")
      if ok and su.toggle then
        su.toggle()
        table.insert(toggled, "Symbol usage toggled")
      end
    end
    if #toggled > 0 then
      vim.notify(table.concat(toggled, " | "), vim.log.levels.INFO, { title = "Code Lens" })
    end
  end, "Toggle Code Lens / Symbol Usage")
end

return {
  -- LuaLS workspace library for Neovim config files (replaces deprecated neodev.nvim)
  {
    "folke/lazydev.nvim",
    ft = "lua",
    cmd = "LazyDev",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },

  -- Minimal Mason tool manager (install servers/linters/formatters on demand via :Mason)
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog" },
    keys = {
      { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason" },
    },
    build = ":MasonUpdate",
    opts = {
      ui = {
        border = "rounded",
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },

  -- Declarative tool installer (manual via :MasonToolsInstall; never runs on startup)
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    cmd = {
      "MasonToolsInstall",
      "MasonToolsInstallSync",
      "MasonToolsUpdate",
      "MasonToolsUpdateSync",
      "MasonToolsClean",
    },
    opts = {
      run_on_start = false,
      ensure_installed = {
        -- LSP servers
        vim.g.python_lsp or "pyright",
        "ruff",
        "lua-language-server",
        "clangd",
        "neocmakelsp",
        "vtsls",
        "json-lsp",
        "marksman",
        "texlab",
        "bash-language-server",
        "yaml-language-server",
        "html-lsp",
        "css-lsp",
        -- Formatters (rustfmt comes from rustup; fish_indent comes from fish)
        "stylua",
        "clang-format",
        "prettier",
        "shfmt",
        -- Linters
        "eslint_d",
        "markdownlint-cli2",
        -- Debug adapters
        "debugpy",
        "codelldb",
      },
    },
  },

  -- Native vim.lsp.config / vim.lsp.enable setup using nvim-lspconfig server defaults
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
    },
    config = function()
      -- Diagnostics UI (matches Monokai/tokyonight look)
      vim.diagnostic.config({
        underline = true,
        update_in_insert = false,
        virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
        severity_sort = true,
        float = { border = "rounded", source = true },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = " ",
            [vim.diagnostic.severity.INFO] = " ",
          },
        },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client then
            lsp_on_attach(client, ev.buf)
          end
        end,
      })

      -- Share blink.cmp capabilities when installed
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok_blink, blink = pcall(require, "blink.cmp")
      if ok_blink and blink.get_lsp_capabilities then
        capabilities = blink.get_lsp_capabilities(capabilities)
      end
      vim.lsp.config("*", { capabilities = capabilities })

      -- Python: pyright (default) or basedpyright, plus ruff for linting/imports
      local python_lsp = vim.g.python_lsp or "pyright"
      vim.lsp.config("ruff", {
        cmd_env = { RUFF_TRACE = "messages" },
        init_options = { settings = { logLevel = "error" } },
      })

      -- C/C++: clangd with tidy checks and UTF-16 offset encoding
      vim.lsp.config("clangd", {
        capabilities = vim.tbl_deep_extend("force", capabilities, {
          offsetEncoding = { "utf-16" },
        }),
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
          usePlaceholders = true,
          completeUnimported = true,
          clangdFileStatus = true,
        },
      })

      -- JSON: lazy-load SchemaStore schemas only when jsonls starts
      vim.lsp.config("jsonls", {
        before_init = function(_, new_config)
          local ok, schemastore = pcall(require, "schemastore")
          if ok then
            new_config.settings = new_config.settings or {}
            new_config.settings.json = new_config.settings.json or {}
            new_config.settings.json.schemas = new_config.settings.json.schemas or {}
            vim.list_extend(new_config.settings.json.schemas, schemastore.json.schemas())
          end
        end,
        settings = {
          json = {
            format = { enable = true },
            validate = { enable = true },
          },
        },
      })

      -- Lua: diagnostics/workspace handled cleanly alongside lazydev.nvim
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            workspace = { checkThirdParty = false },
            completion = { callSnippet = "Replace" },
            codeLens = { enable = true },
            telemetry = { enable = false },
          },
        },
      })

      -- TypeScript/JavaScript: enable reference & implementation code lenses
      vim.lsp.config("vtsls", {
        settings = {
          typescript = {
            referencesCodeLens = { enabled = true, showOnAllFunctions = true },
            implementationsCodeLens = { enabled = true },
          },
          javascript = {
            referencesCodeLens = { enabled = true, showOnAllFunctions = true },
            implementationsCodeLens = { enabled = true },
          },
        },
      })

      -- Enable servers (Rust is managed by rustaceanvim in lua/plugins/lang.lua)
      local servers = {
        python_lsp,
        "ruff",
        "lua_ls",
        "clangd",
        "neocmake",
        "vtsls",
        "jsonls",
        "marksman",
        "texlab",
        "bashls",
        "yamlls",
        "html",
        "cssls",
      }
      local bin_overrides = {
        jsonls = "vscode-json-language-server",
        yamlls = "yaml-language-server",
        html = "vscode-html-language-server",
        cssls = "vscode-css-language-server",
      }
      for _, server in ipairs(servers) do
        local cfg = vim.lsp.config[server]
        local cmd = cfg and cfg.cmd
        local bin = bin_overrides[server] or (type(cmd) == "table" and cmd[1])
        if bin and vim.fn.executable(bin) == 1 then
          vim.lsp.enable(server)
        end
      end
    end,
  },

  -- Inline reference counts for Python, C, and C++ (where LSPs lack code lens)
  {
    "Wansmer/symbol-usage.nvim",
    ft = { "python", "c", "cpp" },
    opts = {
      request_pending_text = false,
      disable = {
        lsp = { "lua_ls", "vtsls", "marksman", "rust-analyzer" },
      },
    },
  },
}
