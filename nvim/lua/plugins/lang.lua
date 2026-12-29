-- Language-specific plugins (lazy-loaded by filetype; SQL lives in dadbod.lua).
return {
  -- Python: virtual environment selector (<leader>cv)
  {
    "linux-cultist/venv-selector.nvim",
    ft = "python",
    cmd = "VenvSelect",
    keys = {
      { "<leader>cv", "<cmd>VenvSelect<cr>", desc = "Select VirtualEnv", ft = "python" },
    },
    opts = {
      options = {
        fd_binary_name = vim.fn.executable("fd") == 1 and "fd" or (vim.fn.executable("fdfind") == 1 and "fdfind" or "fd"),
        notify_user_on_venv_activation = true,
        override_notify = false,
      },
    },
  },

  -- JSON/YAML schemas (loaded on demand by jsonls before_init)
  {
    "b0o/SchemaStore.nvim",
    lazy = true,
    version = false,
  },

  -- Markdown: inline rendering in editor buffers (<leader>um toggle; math handled by snacks.image)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "rmd", "org" },
    opts = {
      code = { sign = false, width = "block", right_pad = 1 },
      heading = { sign = false },
      latex = { enabled = false },
    },
    keys = {
      {
        "<leader>um",
        function()
          require("render-markdown").toggle()
        end,
        desc = "Toggle Render Markdown",
        ft = "markdown",
      },
    },
  },

  -- Markdown/HTML: browser live preview with KaTeX/Mermaid and sync scroll
  {
    "brianhuster/live-preview.nvim",
    tag = "v0.9.7",
    cmd = "LivePreview",
    config = function()
      require("livepreview.config").set({ address = "127.0.0.1" })
    end,
    keys = {
      { "<leader>mp", "<cmd>LivePreview start<cr>", desc = "Start Live Preview" },
      { "<leader>mP", "<cmd>LivePreview close<cr>", desc = "Close Live Preview" },
    },
  },

  -- Markdown: paste clipboard images into notes with auto-generated links
  {
    "HakonHarnes/img-clip.nvim",
    tag = "v0.6.0",
    cmd = "PasteImage",
    opts = {},
    keys = {
      { "<leader>mi", "<cmd>PasteImage<cr>", desc = "Paste Image" },
    },
  },

  -- Markdown: automatic list continuation and checkbox toggling
  {
    "bullets-vim/bullets.vim",
    tag = "2.0.0",
    ft = { "markdown", "text", "gitcommit" },
    init = function()
      vim.g.bullets_set_mappings = 0
      vim.g.bullets_custom_mappings = {
        { "imap", "<CR>", "<Plug>(bullets-newline)" },
        { "nmap", "o", "<Plug>(bullets-newline)" },
        { "nmap", "<leader>mx", "<Plug>(bullets-toggle-checkbox)" },
      }
    end,
  },

  -- Rust: rustaceanvim manages rust-analyzer and debuggables (cross-platform codelldb)
  {
    "mrcjkb/rustaceanvim",
    version = "^6",
    ft = "rust",
    init = function()
      vim.g.rustaceanvim = {
        server = {
          on_attach = function(_, bufnr)
            vim.keymap.set("n", "<leader>cR", function()
              vim.cmd.RustLsp("codeAction")
            end, { desc = "Rust Code Action", buffer = bufnr })
            vim.keymap.set("n", "<leader>dR", function()
              vim.cmd.RustLsp("debuggables")
            end, { desc = "Rust Debuggables", buffer = bufnr })
          end,
          default_settings = {
            ["rust-analyzer"] = {
              cargo = { allFeatures = true, loadOutDirsFromCheck = true, buildScripts = { enable = true } },
              checkOnSave = true,
              procMacro = { enable = true },
              files = {
                exclude = { ".direnv", ".git", "target", "node_modules", "venv", ".venv" },
                watcher = "client",
              },
            },
          },
        },
        dap = function()
          local codelldb = vim.fn.exepath("codelldb")
          if codelldb == "" then
            return {}
          end
          local ext = vim.fn.has("win32") == 1 and ".dll" or (vim.fn.has("macunix") == 1 and ".dylib" or ".so")
          local lib = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "opt", "lldb", "lib", "liblldb" .. ext)
          if (vim.uv or vim.loop).fs_stat(lib) then
            return { adapter = require("rustaceanvim.config").get_codelldb_adapter(codelldb, lib) }
          end
          return {}
        end,
      }
    end,
  },

  -- Rust: Cargo.toml crate version hints and completion
  {
    "Saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      completion = { crates = { enabled = true } },
      lsp = { enabled = true, actions = true, completion = true, hover = true },
    },
  },

  -- C/C++: clangd extensions (AST view, inlay hints helpers)
  {
    "p00f/clangd_extensions.nvim",
    ft = { "c", "cpp", "objc", "objcpp" },
    opts = {
      inlay_hints = { inline = false },
    },
  },

  -- LaTeX: vimtex (eagerly loaded so inverse search works from the PDF viewer)
  {
    "lervag/vimtex",
    lazy = false,
    init = function()
      vim.g.vimtex_view_method = "zathura_simple"
      vim.g.vimtex_mappings_disable = { n = { "K" } } -- keep K for LSP hover
      vim.g.vimtex_quickfix_method = vim.fn.executable("pplatex") == 1 and "pplatex" or "latexlog"
    end,
  },
}
