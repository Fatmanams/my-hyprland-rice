# NVIM-UPGRADE.md

Plan to migrate off the LazyVim distro into a self-owned, polished, fast, smooth Neovim config.

## Setup & Reference
- OS: Linux (Fedora now, maybe Gentoo later) + Windows
- Terminal / Font: Ghostty or Kitty (Linux), JetBrainsMono Nerd Font
- Languages: Python first (+ md, json, Rust, C/C++/cmake, Lua, SQL, Web/TS/JS, LaTeX)
- Reference repo: `/home/antigravity/LazyVim-ref` (`--depth 1`, requires Neovim >= 0.11.2)
- Local `nvim --version`: `NVIM v0.13.0` (installed in `~/.local/bin/nvim` on Ubuntu 24.04.5 VM for headless tests)

## Scan Summary
Current `nvim/` is a LazyVim v8 starter (`lazyvim.json`, 18 extras, stub `keymaps.lua`/`autocmds.lua`).

- Manager: `lazy.nvim` (`defaults.lazy=false`, `version=false`, `checker.enabled=true`, `netrwPlugin` enabled)
- Extras (18): `mini-surround`, `neogen`, `dap.nlua`, `dial`, `fzf`, `inc-rename`, `prettier`, `lang.{clangd,cmake,python,rust,sql,tex}`, `test.core`, `ui.mini-animate`, `ui.treesitter-context`, `linting.eslint`, `lsp.neoconf`
- UI/DB: `tokyonight` (night) + Monokai overrides; `transparent.nvim` (`lazy=false`); `bufferline` (Monokai, `neo-tree` offset); `snacks` dashboard (`"FATMAN"`); `vim-dadbod-ui` (`<leader>D`, `MYSQL_URL`)
- LSP/Options: LazyVim-managed (`pyright` + `ruff`); `mapleader=" "`, `smoothscroll=true`, node/perl/ruby providers off
- Issues: deprecated `neodev` in `.neoconf.json`; `transparent.nvim` duplicates native transparency; duplicated Monokai palette & stale `neo-tree` offset in `bufferline.lua`; `tokyonight` missing `priority=1000`; blank-looking dashboard icons; `mini.animate` overlaps `snacks.scroll`

## Baselines
- `checkhealth lazy`: clean (0 errors, 0 warnings; `rocks.enabled=false`)
- `--startuptime` (VM, after Group 1 standalone): `27.4 ms`
- `:Lazy profile` startup time: pending (Fedora/Windows)

## Ratings (/10) — Before
Looks 7 · Animations 6 · Startup 5 · Features 8 · Keymaps 4 · Structure 4 · Python 7

## Ranked Plan Summary (min Neovim | verdict)
- (a) Fixes (all recommend): drop LazyVim wrapper (0.11+); native tokyonight transparency + `priority=1000`; shared `palette.lua` + bufferline/dashboard fixes; `lazydev.nvim` replacing `neodev` (0.10+); `defaults.lazy=true`, `checker=false`, disable `netrwPlugin`; remove `mini.animate` overlap.
- (b) LazyVim ports: rec `snacks.nvim`, Python (`pyright`/`basedpyright` + `ruff` hover-off + `venv-selector`, 0.11+), `blink.cmp`, `conform.nvim`, `which-key` (helix), `gitsigns`, `flash`, `mini.{ai,pairs,surround}`, `ts-comments`, `lualine`, `mini.icons`; opt `noice`, `trouble`+`todo-comments`, `dap-python`+`neotest-python`; skip `dial`, `inc-rename`, `neogen`, `dap.nlua`, `lsp.neoconf`.
- (c) Own picks: rec keep `vim-dadbod-ui`, minimal `mason.nvim`; opt `smear-cursor.nvim`, `dropbar.nvim` (`yazi.nvim`/`oil.nvim` skipped).

## Phase 4 Answers
- Vibe: Full polished IDE (popups, cmdline palette, breadcrumbs, icons)
- Theme & transparency: `tokyonight-night` + Monokai syntax overrides, native transparency
- Animations: Expressive (`snacks.scroll` + `smear-cursor.nvim`)
- Priority: Features & looks first
- Keymaps & leader: Space leader, LazyVim-style groups (`<leader>f/c/g/b/x/s/u`), owned in `keymaps.lua`
- Other languages: md, json, Rust, C/C++ (clangd/cmake), Lua, SQL (dadbod), Web/TS/JS (eslint/prettier), LaTeX
- Dashboard: Keep `snacks.dashboard` (`"FATMAN"` header), restore Nerd Font icons & quick actions
- File explorer: `snacks.explorer` sidebar
- Tabs: Keep `bufferline.nvim` (transparent Monokai, always shown, `snacks_layout_box` offset)
- Breadcrumbs: `dropbar.nvim` winbar breadcrumbs
- Optional picked: `noice.nvim`, `trouble.nvim` + `todo-comments.nvim`, `nvim-dap` + `dap-python` + `neotest-python`
- Build order: Core & theme -> LSP/Python/langs -> UI polish & animations -> Optional tools

## Ordered Features (Implementation Checklist)

### 0. First Steps
- [x] Branch backup (`feat/nvim-upgrade` branched from clean `main`) — done
- [x] Central toggles file (`lua/config/toggles.lua`) for animations & visual effects — done + tested

### 1. Core & Theme Fixes
- [x] Standalone `lazy.nvim` bootstrap (`defaults.lazy=true`, `checker=false`, `rocks=false`, disable `netrwPlugin`); remove LazyVim wrapper & `lazyvim.json` — done + tested (`27.4 ms`)
- [x] Core `options.lua`, `autocmds.lua`, and owned `keymaps.lua` (Space leader, `<leader>f/c/g/b/x/s/u`) — done + tested
- [x] Shared `lua/config/palette.lua` (Monokai hex table) — done + tested
- [x] `tokyonight.nvim` (`night`, `transparent=true`, `priority=1000`, Monokai syntax + LSP tokens); drop `transparent.nvim` — done + tested (runtime toggle preserves Monokai)
- [x] `mini.icons` (mocks `nvim-web-devicons`), `which-key.nvim` (helix preset), `gitsigns.nvim` — done + tested
- [x] `flash.nvim`, `mini.ai`, `mini.pairs`, `mini.surround`, `ts-comments.nvim` — done + tested

### 2. LSP, Completion, Python & Languages
- [ ] `lazydev.nvim` (`ft="lua"`); remove deprecated `neodev` from `.neoconf.json`
- [ ] Minimal `mason.nvim` + native `vim.lsp.config` (0.11+) setup & keymaps
- [ ] `nvim-treesitter` + `treesitter-context` (parsers for all selected langs)
- [ ] `blink.cmp` + `friendly-snippets` (Rust completion, auto-brackets, cmdline)
- [ ] `conform.nvim` (format-on-save: `ruff_format`, `stylua`, `prettier`, LSP fallback) + `nvim-lint` (`eslint`)
- [ ] Python stack: `pyright` (or `basedpyright`) + `ruff` (`hoverProvider=false`) + `venv-selector.nvim`
- [ ] Other langs (lazy by ft): Markdown, JSON, Rust, C/C++ (clangd/cmake), Lua, SQL (`vim-dadbod-ui`), Web/TS/JS, LaTeX

### 3. UI Polish & Animations
- [ ] `snacks.nvim`: dashboard (`"FATMAN"`, Nerd Font icons), explorer, picker, indent, scope, words, input, notifier, scroll
- [ ] `bufferline.nvim` (shared Monokai palette, transparent, `always_show_bufferline=true`, `snacks_layout_box` offset)
- [ ] `lualine.nvim` (transparent/matching theme, git, diagnostics, root/path, lazy/noice/dap status)
- [ ] `dropbar.nvim` (clickable winbar breadcrumbs)
- [ ] `noice.nvim` (floating cmdline, LSP hover/signature, mini routes)
- [ ] `trouble.nvim` + `todo-comments.nvim` (diagnostics, symbols, TODO drawers)
- [ ] `smear-cursor.nvim` (expressive cursor glide; drop `mini.animate`)

### 4. Optional Tools (Debug & Tests)
- [ ] `nvim-dap` + `nvim-dap-ui` + `nvim-dap-python` (`debugpy-adapter`)
- [ ] `neotest` + `neotest-python` (`pytest` runner)
- [ ] Verify Windows + Fedora/Gentoo paths, Ghostty/Kitty transparency, Nerd Font icons, and compare new startup baseline
