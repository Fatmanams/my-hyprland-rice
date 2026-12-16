-- lua/plugins/completion.lua
-- blink.cmp: Fast completion engine with LSP, snippets, path, buffer sources

return {
  -- ============================================================
  -- BLINK.CMP - Fast completion engine
  -- ============================================================
  {
    "saghen/blink.cmp",
    version = "*", -- Use latest release
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      "rafamadriz/friendly-snippets", -- Snippet collection
      "xzbdmw/colorful-menu.nvim",    -- Colored completion menu items
    },
    opts = function()
      local colors = require("tokyonight.colors").setup()
      -- Custom kind icons (replaces lazyvim.config.icons.kinds)
      local kind_icons = {
        Array = " ",
        Boolean = " ",
        Class = " ",
        Color = " ",
        Constant = " ",
        Constructor = " ",
        Enum = " ",
        EnumMember = " ",
        Event = " ",
        Field = " ",
        File = " ",
        Folder = " ",
        Function = " ",
        Interface = " ",
        Key = " ",
        Keyword = " ",
        Method = " ",
        Module = " ",
        Namespace = " ",
        Null = " ",
        Number = " ",
        Object = " ",
        Operator = " ",
        Package = " ",
        Property = " ",
        Reference = " ",
        Snippet = " ",
        String = " ",
        Struct = " ",
        Text = " ",
        TypeParameter = " ",
        Unit = " ",
        Value = " ",
        Variable = " ",
      }
      return {
        -- Enable completion for these modes
        enabled = function()
          return vim.bo.buftype ~= "prompt" and vim.b.completion ~= false
        end,

        -- Keymaps
        keymap = {
          preset = "enter", -- Enter confirms, Tab/S-Tab navigate
          ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
          ["<C-e>"] = { "hide" },
          ["<C-y>"] = { "select_and_accept" },
          ["<C-p>"] = { "select_prev", "fallback" },
          ["<C-n>"] = { "select_next", "fallback" },
          ["<C-b>"] = { "scroll_documentation_up", "fallback" },
          ["<C-f>"] = { "scroll_documentation_down", "fallback" },
          ["<Tab>"] = { "snippet_forward", "fallback" },
          ["<S-Tab>"] = { "snippet_backward", "fallback" },
          ["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
        },

        -- Completion menu appearance
        completion = {
          trigger = {
            show_on_keyword = true,
            show_on_trigger_character = true,
            show_on_accept_on_trigger_character = true,
            show_on_insert_on_trigger_character = true,
          },
          list = {
            selection = { preselect = true, auto_insert = false },
            max_items = 20,
            cycle = {
              from_bottom = true,
              from_top = true,
            },
          },
          menu = {
            enabled = true,
            border = "rounded",
            winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:BlinkCmpMenuSelection,Search:None",
            draw = {
              treesitter = { "lsp" },
              columns = { { "kind_icon", "label", "label_description", gap = 1 }, { "kind" } },
              components = {
                label = {
                  text = function(ctx)
                    return require("colorful-menu").blink_components_text(ctx)
                  end,
                  highlight = function(ctx)
                    return require("colorful-menu").blink_components_highlight(ctx)
                  end,
                },
                kind_icon = {
                  text = function(ctx)
                    return kind_icons[ctx.kind] or " "
                  end,
                },
              },
            },
          },
          documentation = {
            auto_show = true,
            auto_show_delay_ms = 100,
            window = {
              border = "rounded",
              winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder",
            },
          },
          ghost_text = {
            enabled = true, -- Inline ghost text preview
          },
        },

        -- Signature help
        signature = {
          enabled = true,
          window = {
            border = "rounded",
            winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder",
          },
        },

        -- Sources
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
          providers = {
            lsp = {
              name = "LSP",
              enabled = true,
              async = true,
              timeout_ms = 500,
            },
            path = {
              name = "Path",
              enabled = true,
              max_items = 10,
            },
            snippets = {
              name = "Snippets",
              enabled = true,
              max_items = 5,
            },
            buffer = {
              name = "Buffer",
              enabled = true,
              max_items = 5,
              opts = {
                get_bufnrs = function()
                  return vim.tbl_filter(function(buf)
                    return vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "TelescopePrompt"
                  end, vim.api.nvim_list_bufs())
                end,
              },
            },
          },
        },

        -- Fuzzy matching
        fuzzy = {
          implementation = "prefer_rust_with_warning",
          prebuilt_binaries = {
            download = true,
            force_version = nil,
            force_system_triple = nil,
          },
          sorts = {
            "score",
            "sort_text",
            "label",
            "kind",
          },
        },

        -- Appearance
        appearance = {
          use_nvim_cmp_as_default = false,
          nerd_font_variant = "mono",
          kind_icons = kind_icons,
        },

        -- Completion for cmdline
        cmdline = {
          enabled = true,
          keymap = {
            preset = "inherit",
            ["<CR>"] = { "accept_and_enter", "fallback" },
          },
          completion = {
            menu = {
              auto_show = true,
            },
          },
        },
      }
    end,
    config = function(_, opts)
      -- Setup colorful-menu for colored completion items
      require("colorful-menu").setup({
        ls = {
          lua_ls = { arguments_hl = "@comment" },
          gopls = { arguments_hl = "@comment" },
        },
        fallback_highlight = "@variable",
        max_width = 60,
      })
      require("blink.cmp").setup(opts)
    end,
  },

  -- ============================================================
  -- FRIENDLY-SNIPPETS - Snippet collection
  -- ============================================================
  {
    "rafamadriz/friendly-snippets",
    event = "InsertEnter",
  },

  -- ============================================================
  -- COLORFUL-MENU.NVIM - Colored completion menu items
  -- ============================================================
  {
    "xzbdmw/colorful-menu.nvim",
    lazy = true,
  },
}