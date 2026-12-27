-- Standalone lazy.nvim bootstrap (no LazyVim distro wrapper).
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Load core editor options before plugins initialize
require("config.options")

-- Load keymaps and autocmds on VeryLazy so startup stays snappy
vim.api.nvim_create_autocmd("User", {
  pattern = "VeryLazy",
  once = true,
  callback = function()
    require("config.keymaps")
    require("config.autocmds")
  end,
})

-- Register PDF viewer lazily before CLI file args trigger BufReadCmd
vim.api.nvim_create_autocmd("BufReadCmd", {
  group = vim.api.nvim_create_augroup("user_pdfview_entry", { clear = true }),
  pattern = { "*.pdf", "*.PDF" },
  callback = function(ev)
    require("config.pdf").open(ev.match, { source_buf = ev.buf })
  end,
})
vim.api.nvim_create_user_command("PdfView", function(cmd)
  require("config.pdf").open(cmd.args ~= "" and cmd.args or nil)
end, { nargs = "?", complete = "file", desc = "Open PDF in multi-page viewer" })
vim.api.nvim_create_user_command("PdfViewText", function(cmd)
  require("config.pdf").open(cmd.args ~= "" and cmd.args or nil, { mode = "text" })
end, { nargs = "?", complete = "file", desc = "Open PDF in text mode" })
vim.api.nvim_create_user_command("PdfPage", function(cmd)
  local page = tonumber(cmd.args)
  if not page then
    vim.notify("Usage: :PdfPage <number>", vim.log.levels.WARN, { title = "PDF View" })
    return
  end
  require("config.pdf").goto_page(page)
end, { nargs = 1, desc = "Jump to page in active PDF viewer" })

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  defaults = {
    lazy = true, -- lazy-load custom plugins by default for fast startup
    version = false,
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = {
    enabled = false, -- manual :Lazy update keeps startup quiet and offline-safe
    notify = false,
  },
  rocks = {
    enabled = false, -- no plugins require luarocks/hererocks
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "netrwPlugin", -- replaced by snacks.explorer
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
