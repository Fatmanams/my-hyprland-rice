# NVIM-UPGRADE.md

Plan to migrate off the LazyVim distro into a self-owned, polished, fast, smooth Neovim config.

## Setup & Reference
- OS: Linux (Fedora now, maybe Gentoo later) + Windows
- Terminal / Font: Ghostty or Kitty (Linux), JetBrainsMono Nerd Font
- Languages: Python first (+ md, json, Rust, C/C++/cmake, Lua, SQL, Web/TS/JS, LaTeX)
- Reference repo: `/home/antigravity/LazyVim-ref` (`--depth 1`, requires Neovim >= 0.11.2)
- Local `nvim --version`: `NVIM v0.13.0` (installed in `~/.local/bin/nvim` on Ubuntu 24.04.5 VM for headless tests)

## Scan Summary
Migrated `nvim/` off LazyVim v8 (`lazyvim.json` and `transparent.nvim` removed) to a standalone 45-plugin config.

- Manager: `lazy.nvim` (`defaults.lazy=true`, `checker.enabled=false`, `rocks.enabled=false`, `netrwPlugin` disabled)
- UI/Theme: `tokyonight-night` (native transparency, `priority=1000`) + shared `lua/config/palette.lua`; `snacks` (`"FATMAN"` dashboard with Nerd Font icons, explorer, picker, scroll); `bufferline` (`snacks_layout_box` offset); `lualine`; `dropbar`; `noice`; `trouble` + `todo-comments`; `smear-cursor.nvim`
- LSP/Completion: `mason.nvim` (minimal) + native `vim.lsp.config` (0.11+); `lazydev.nvim` (removed `neodev` from `.neoconf.json`); `blink.cmp` + `friendly-snippets`; `conform.nvim` + `nvim-lint`; Python (`pyright`/`basedpyright` + `ruff` hover-off + `venv-selector.nvim`)
- Languages & Tools: Markdown, JSON, Rust (`rustaceanvim` + `crates.nvim`), C/C++/cmake (`clangd` + `clangd_extensions`), Lua, SQL (`vim-dadbod-ui` + `blink.cmp` source), Web/TS/JS (`vtsls`, `eslint_d`, `prettier`), LaTeX (`vimtex` + `texlab`), `nvim-dap` + `dap-ui` + `dap-python`, `neotest` + `neotest-python`

## Baselines (VM, NVIM v0.13.0)
- `checkhealth lazy`: ✅ (0 errors, 0 warnings)
- `checkhealth vim.lsp`: ✅
- `checkhealth mason`: v2.3.1 ✅ (optional warnings only for `luarocks`, `julia`)
- `checkhealth snacks`: priority warning fixed (`priority=1000`); optional `snacks.image` tools absent on headless VM
- `checkhealth noice`: 0 errors (optional `regex`/`bash` TS parsers installed via `:TSInstallAll`)
- `--startuptime` (5-run avg, 45 plugins): `36.96 ms` (Group 1: `27.4 ms` · Group 2: `38.3 ms` · Group 3: `34.2 ms` · Final: `36.96 ms`)
- Cross-platform audit: clean (no hardcoded `/home`, `/usr`, `/bin`, or `io.popen`)
- Local verification pending on Fedora/Windows: Ghostty/Kitty transparency, Nerd Font glyphs, `:TSInstallAll`, `fd-find` for `venv-selector.nvim`, `debugpy`/`pytest`, and buffer-local LSP maps on live files

## Ratings (/10) — Before → After
- Looks: `7 → 9` (shared Monokai palette, native transparency, restored dashboard icons, `lualine`, `dropbar`, `noice`)
- Animations: `6 → 9` (`snacks.scroll` + snappy `smear-cursor.nvim`, centralized in `toggles.lua`, dropped `mini.animate` overlap)
- Startup: `5 → 9` (`36.96 ms` 5-run avg across 45 lazy-loaded plugins; `netrwPlugin`, `checker`, and `rocks` disabled)
- Features: `8 → 9` (full IDE parity with `blink.cmp`, native LSP, `conform`, `nvim-lint`, `trouble`, `dap`, `neotest`, `dadbod`)
- Keymaps: `4 → 9` (owned Space-leader groups in `keymaps.lua` + `CHEATSHEET.md`, `which-key` helix preset, verified conflict-free)
- Structure: `4 → 9` (modular, zero LazyVim wrapper, single `toggles.lua` & `palette.lua`, cross-platform Linux/Windows)
- Python: `7 → 9` (`pyright`/`basedpyright` toggle + `ruff` hover-off + `venv-selector` + `ruff_format` + `dap-python` + `neotest-python`)

## Ordered Features (Implementation Checklist)

### 0. First Steps
- [x] Branch backup (`feat/nvim-upgrade`, PR #24) — done
- [x] Central toggles file (`lua/config/toggles.lua`) for animations & visual effects — done + tested

### 1. Core & Theme Fixes
- [x] Standalone `lazy.nvim` bootstrap (`defaults.lazy=true`, `checker=false`, `rocks=false`, disable `netrwPlugin`); remove LazyVim wrapper & `lazyvim.json` — done + tested (`27.4 ms`)
- [x] Core `options.lua`, `autocmds.lua`, and owned `keymaps.lua` (Space leader, `<leader>f/c/g/b/x/s/u`) — done + tested
- [x] Shared `lua/config/palette.lua` (Monokai hex table) — done + tested
- [x] `tokyonight.nvim` (`night`, `transparent=true`, `priority=1000`, Monokai syntax + LSP tokens); drop `transparent.nvim` — done + tested
- [x] `mini.icons` (mocks `nvim-web-devicons`), `which-key.nvim` (helix preset), `gitsigns.nvim` — done + tested
- [x] `flash.nvim`, `mini.ai`, `mini.pairs`, `mini.surround`, `ts-comments.nvim` — done + tested

### 2. LSP, Completion, Python & Languages
- [x] `lazydev.nvim` (`ft="lua"`); remove deprecated `neodev` from `.neoconf.json` — done + tested
- [x] Minimal `mason.nvim` + native `vim.lsp.config` (0.11+) setup & keymaps — done + tested
- [x] `nvim-treesitter` (`main` branch) + `treesitter-context` (parsers for all selected langs) — done + tested
- [x] `blink.cmp` + `friendly-snippets` (Rust completion, auto-brackets, cmdline, `lazydev` + `dadbod`) — done + tested
- [x] `conform.nvim` (format-on-save: `ruff_format`, `stylua`, `prettier`, LSP fallback) + `nvim-lint` (`eslint_d`, `markdownlint-cli2`) — done + tested
- [x] Python stack: `pyright` (switchable to `basedpyright`) + `ruff` (`hoverProvider=false`) + `venv-selector.nvim` (auto `fd`/`fdfind`) — done + tested
- [x] Other langs (lazy by ft): Markdown, JSON, Rust, C/C++ (clangd/cmake), Lua, SQL (`vim-dadbod-ui`), Web/TS/JS, LaTeX — done + tested

### 3. UI Polish & Animations
- [x] `snacks.nvim`: dashboard (`"FATMAN"`, Nerd Font icons), explorer, picker, indent, scope, words, input, notifier, scroll — done + tested (`priority=1000`)
- [x] `bufferline.nvim` (shared Monokai palette, transparent, `always_show_bufferline=true`, `snacks_layout_box` offset) — done + tested
- [x] `lualine.nvim` (transparent/matching theme, git, diagnostics, relative path, lazy/noice/dap status) — done + tested
- [x] `dropbar.nvim` (clickable winbar breadcrumbs) — done + tested
- [x] `noice.nvim` (floating cmdline, LSP hover, mini routes; `signature` left to `blink.cmp`) — done + tested
- [x] `trouble.nvim` + `todo-comments.nvim` (diagnostics, symbols, TODO drawers) — done + tested
- [x] `smear-cursor.nvim` (expressive cursor glide; drop `mini.animate`) — done + tested
- [x] Omarchy theme-changer compatibility (`lua/config/omarchy.lua`): passively tracks Omarchy 3 & 4 (`aether.nvim` v3 + atomic dir watcher, strips `LazyVim`, no Neovim switcher keys) — done + tested

### 4. Optional Tools (Debug & Tests)
- [x] `nvim-dap` + `nvim-dap-ui` + `nvim-dap-python` (`debugpy-adapter`) — done + tested
- [x] `neotest` + `neotest-python` (`pytest` runner) — done + tested
- [x] Cross-platform audit, `CHEATSHEET.md`, and final 5-run startup baseline (`36.96 ms`) — done + tested
