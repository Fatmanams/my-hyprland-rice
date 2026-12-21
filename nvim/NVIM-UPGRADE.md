# NVIM-UPGRADE.md
Plan to migrate off the LazyVim distro into a self-owned, polished, fast, smooth Neovim config.

## Setup & Reference
- OS: Linux (Fedora now, maybe Gentoo later) + Windows
- Terminal / Font: Ghostty or Kitty (Linux), JetBrainsMono Nerd Font
- Languages: Python first (+ md, json, Rust, C/C++/cmake, Lua, SQL, Web/TS/JS, LaTeX)
- Reference repo: `/home/antigravity/LazyVim-ref` (`--depth 1`, requires Neovim >= 0.11.2)
- Local `nvim --version`: pending (not installed in remote Ubuntu 24.04.5 VM)

## Scan Summary
Current `nvim/` **is a LazyVim v8 starter** (`lazyvim.json`, 18 extras, stub `keymaps.lua`/`autocmds.lua`).
- Manager: `lazy.nvim` (`defaults.lazy=false`, `version=false`, `checker.enabled=true`, `netrwPlugin` enabled)
- Extras (18): `mini-surround`, `neogen`, `dap.nlua`, `dial`, `fzf`, `inc-rename`, `prettier`, `lang.{clangd,cmake,python,rust,sql,tex}`, `test.core`, `ui.mini-animate`, `ui.treesitter-context`, `linting.eslint`, `lsp.neoconf`
- UI/DB: `tokyonight` (`night`) + Monokai overrides; `transparent.nvim` (`lazy=false`); `bufferline` (Monokai, `neo-tree` offset); `snacks` dashboard ("FATMAN"); `vim-dadbod-ui` (`<leader>D`, `MYSQL_URL`)
- LSP/Options: LazyVim-managed (`pyright` + `ruff`); `mapleader=" "`, `smoothscroll=true`, node/perl/ruby providers off
- Issues: deprecated `neodev` in `.neoconf.json`; `transparent.nvim` duplicates native transparency; duplicated Monokai palette & stale `neo-tree` offset in `bufferline.lua`; `tokyonight` missing `priority=1000`; blank-looking dashboard icons; `mini.animate` overlaps `snacks.scroll`

## Baselines (pending — run on Fedora/Windows)
- `checkhealth`: pending (`nvim` absent on VM)
- `--startuptime`: pending (`nvim` absent on VM)
- `:Lazy profile` startup time: pending (paste before Prompt 2 edits)

## Ratings (/10) — Before
Looks 7 · Animations 6 · Startup 5 · Features 8 · Keymaps 4 · Structure 4 · Python 7

## Ranked Plan Summary (min Neovim | verdict)
- **(a) Fixes (all recommend):** drop LazyVim wrapper (`0.11+`); native `tokyonight` transparency + `priority=1000`; shared `palette.lua` + `bufferline`/dashboard fixes; `lazydev.nvim` replacing `neodev` (`0.10+`); `defaults.lazy=true`, `checker=false`, disable `netrwPlugin`; remove `mini.animate` overlap.
- **(b) LazyVim ports:** *rec* `snacks.nvim`, Python (`pyright`/`basedpyright` + `ruff` hover-off + `venv-selector`, `0.11+`), `blink.cmp`, `conform.nvim`, `which-key` (`helix`), `gitsigns`, `flash`, `mini.{ai,pairs,surround}`, `ts-comments`, `lualine`, `mini.icons`; *opt* `noice`, `trouble`+`todo-comments`, `dap-python`+`neotest-python`; *skip* `dial`, `inc-rename`, `neogen`, `dap.nlua`, `lsp.neoconf`.
- **(c) Own picks:** *rec* keep `vim-dadbod-ui`, minimal `mason.nvim`; *opt* `smear-cursor.nvim`, `dropbar.nvim` (`yazi.nvim`/`oil.nvim` skipped).

## Phase 4 Answers
- Vibe: Full polished IDE (popups, cmdline palette, breadcrumbs, icons)
- Theme & transparency: `tokyonight-night` + Monokai syntax overrides, native transparency
- Animations: Expressive (`snacks.scroll` + `smear-cursor.nvim`)
- Priority: Features & looks first
- Keymaps & leader: Space leader, LazyVim-style groups (`<leader>f/c/g/b/x/s/u`), owned in `keymaps.lua`
- Other languages: md, json, Rust, C/C++ (`clangd`/`cmake`), Lua, SQL (`dadbod`), Web/TS/JS (`eslint`/`prettier`), LaTeX
- Dashboard: Keep `snacks.dashboard` ("FATMAN" header), restore Nerd Font icons & quick actions
- File explorer: `snacks.explorer` sidebar
- Tabs: Keep `bufferline.nvim` (transparent Monokai, always shown, `snacks_layout_box` offset)
- Breadcrumbs: `dropbar.nvim` winbar breadcrumbs
- Optional picked: `noice.nvim`, `trouble.nvim` + `todo-comments.nvim`, `nvim-dap` + `dap-python` + `neotest-python`
- Build order: Core & theme -> LSP/Python/langs -> UI polish & animations -> Optional tools

## Ordered Features (Implementation Checklist)
### 1. Core & Theme Fixes
- [ ] `todo` — Standalone `lazy.nvim` bootstrap (`defaults.lazy=true`, `checker=false`, disable `netrwPlugin`); remove LazyVim wrapper & `lazyvim.json`
- [ ] `todo` — Core `options.lua`, `autocmds.lua`, and owned `keymaps.lua` (Space leader, `<leader>f/c/g/b/x/s/u`)
- [ ] `todo` — Shared `lua/config/palette.lua` (Monokai hex table)
- [ ] `todo` — `tokyonight.nvim` (`night`, `transparent=true`, `priority=1000`, Monokai syntax + LSP tokens); drop `transparent.nvim`
- [ ] `todo` — `mini.icons` (mocks `nvim-web-devicons`), `which-key.nvim` (`helix` preset), `gitsigns.nvim`
- [ ] `todo` — `flash.nvim`, `mini.ai`, `mini.pairs`, `mini.surround`, `ts-comments.nvim`

### 2. LSP, Completion, Python & Languages
- [ ] `todo` — `lazydev.nvim` (`ft="lua"`); remove deprecated `neodev` from `.neoconf.json`
- [ ] `todo` — Minimal `mason.nvim` + native `vim.lsp.config` (0.11+) setup & keymaps
- [ ] `todo` — `nvim-treesitter` + `treesitter-context` (parsers for all selected langs)
- [ ] `todo` — `blink.cmp` + `friendly-snippets` (Rust completion, auto-brackets, cmdline)
- [ ] `todo` — `conform.nvim` (format-on-save: `ruff_format`, `stylua`, `prettier`, LSP fallback) + `nvim-lint` (`eslint`)
- [ ] `todo` — Python stack: `pyright` (or `basedpyright`) + `ruff` (`hoverProvider=false`) + `venv-selector.nvim`
- [ ] `todo` — Other langs (lazy by `ft`): Markdown, JSON, Rust, C/C++ (`clangd`/`cmake`), Lua, SQL (`vim-dadbod-ui`), Web/TS/JS, LaTeX

### 3. UI Polish & Animations
- [ ] `todo` — `snacks.nvim`: `dashboard` ("FATMAN", Nerd Font icons), `explorer`, `picker`, `indent`, `scope`, `words`, `input`, `notifier`, `scroll`
- [ ] `todo` — `bufferline.nvim` (shared Monokai palette, transparent, `always_show_bufferline=true`, `snacks_layout_box` offset)
- [ ] `todo` — `lualine.nvim` (transparent/matching theme, git, diagnostics, root/path, lazy/noice/dap status)
- [ ] `todo` — `dropbar.nvim` (clickable winbar breadcrumbs)
- [ ] `todo` — `noice.nvim` (floating cmdline, LSP hover/signature, mini routes)
- [ ] `todo` — `trouble.nvim` + `todo-comments.nvim` (diagnostics, symbols, TODO drawers)
- [ ] `todo` — `smear-cursor.nvim` (expressive cursor glide; drop `mini.animate`)

### 4. Optional Tools (Debug & Tests)
- [ ] `todo` — `nvim-dap` + `nvim-dap-ui` + `nvim-dap-python` (`debugpy-adapter`)
- [ ] `todo` — `neotest` + `neotest-python` (`pytest` runner)
- [ ] `todo` — Verify Windows + Fedora/Gentoo paths, Ghostty/Kitty transparency, Nerd Font icons, and compare new startup baseline
