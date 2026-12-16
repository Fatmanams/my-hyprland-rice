-- lua/config/autocmds.lua
-- Custom autocmds (loaded on VeryLazy)

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- ============================================================
-- GENERAL
-- ============================================================

-- Highlight on yank
autocmd("TextYankPost", {
  group = augroup("highlight_yank", { clear = true }),
  pattern = "*",
  callback = function()
    vim.highlight.on_yank({ higroup = "Visual", timeout = 200 })
  end,
})

-- Resize splits when window resized
autocmd("VimResized", {
  group = augroup("resize_splits", { clear = true }),
  callback = function()
    vim.cmd("tabdo wincmd =")
  end,
})

-- Go to last location when opening a buffer
autocmd("BufReadPost", {
  group = augroup("last_loc", { clear = true }),
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.bo[buf].buftype ~= "" then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close some filetypes with <q>
autocmd("FileType", {
  group = augroup("close_with_q", { clear = true }),
  pattern = {
    "PlenaryTestPopup", "help", "lspinfo", "man", "notify", "qf", "query",
    "spectre_panel", "startuptime", "tsplayground", "neotest-output",
    "checkhealth", "neotest-summary", "neotest-output-panel",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})

-- Wrap and check spelling in text filetypes
autocmd("FileType", {
  group = augroup("wrap_spell", { clear = true }),
  pattern = { "gitcommit", "markdown", "text", "plaintex" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Fix conceallevel for json
autocmd("FileType", {
  group = augroup("json_conceal", { clear = true }),
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- ============================================================
-- ANIMATIONS / VISUAL
-- ============================================================

-- Refresh bufferline on transparency change
autocmd("User", {
  pattern = "TransparencyChanged",
  callback = function()
    pcall(vim.cmd, "BufferlineRefresh")
  end,
})

-- Disable animations in large files
autocmd("BufReadPre", {
  group = augroup("bigfile_disable_animations", { clear = true }),
  callback = function(event)
    local max_size = 1024 * 1024 -- 1MB
    local ok, stats = pcall(vim.loop.fs_stat, event.file)
    if ok and stats and stats.size > max_size then
      vim.b[event.buf].animations_disabled = true
    end
  end,
})

-- ============================================================
-- TERMINAL
-- ============================================================

-- Auto enter insert mode in terminal
autocmd("TermOpen", {
  group = augroup("term_settings", { clear = true }),
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
    vim.cmd("startinsert")
  end,
})

-- ============================================================
-- LAZYVIM DEFAULTS (we keep some, disable others)
-- ============================================================

-- Disable LazyVim's autoformat toggle (we have our own)
vim.g.autoformat = true

-- Disable LazyVim's root dir detection for neo-tree
vim.g.root_spec = { "lsp", { ".git", "lua" }, "cwd" }