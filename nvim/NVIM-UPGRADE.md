# NVIM-UPGRADE.md

Migration notes for moving `nvim/` off LazyVim into a standalone, modular Neovim config using `lazy.nvim`.

## Setup & Target Environment
- Main target: Linux (Fedora), Ghostty, Hyprland, JetBrainsMono Nerd Font (with `pwsh` shell fallback on Windows in `lua/config/options.lua`)
- Languages: Python first (+ Markdown, JSON/YAML, Rust, C/C++/CMake, Lua, SQL, Web/TS/JS, LaTeX)
- Verification VM: Ubuntu 24.04 with `NVIM v0.13.0` (`~/.local/bin/nvim`) and `stylua 2.7.0` (`~/.local/bin/stylua`)

## Current Config Summary (`main`)
Standalone `lazy.nvim` config (`lazy-lock.json`: 65 plugins total; 53 active when Omarchy is absent, 12 Omarchy theme plugins conditional on `omarchy.is_present()`).

- **Manager**: `lazy.nvim` (`defaults.lazy = true`, `checker.enabled = false`, `rocks.enabled = false`, `netrwPlugin` disabled)
- **Theme / UI**: `tokyonight-night` (`transparent = true`, `priority = 1000`) + shared `lua/config/palette.lua`; `lua/config/omarchy.lua` (live theme tracking for Omarchy 3 & 4, `:OmarchyReload`, upfront declaration of all 13 Omarchy theme plugins with single unified `omacom/aether.nvim` v3); `snacks.nvim` (`"FATMAN"` dashboard, explorer, picker, image with `"pdf"` excluded, indent, scope, words, input, notifier, scroll); `bufferline.nvim` (Monokai colors under `tokyonight` only, `snacks_layout_box` offset); `lualine.nvim` (Monokai theme under `tokyonight-night`, `"auto"` otherwise; currently includes `lazy.status` segment); `dropbar.nvim`; `noice.nvim`; `trouble.nvim` + `todo-comments.nvim`; `smear-cursor.nvim`
- **LSP / Completion**: `mason.nvim` + `mason-tool-installer.nvim` (manual `:MasonToolsInstall`, `run_on_start = false`) + native `vim.lsp.config` (0.11+); `lazydev.nvim` (`ft = "lua"`); `symbol-usage.nvim` (Python/C/C++); `blink.cmp` + `friendly-snippets`; `conform.nvim` + `nvim-lint`; Python (`pyright` / `basedpyright` toggle + `ruff` hover-off + `venv-selector.nvim`)
- **Languages & Tools**: Markdown (`render-markdown.nvim`, `live-preview.nvim`, `img-clip.nvim`, `bullets.vim`), JSON/YAML (`SchemaStore.nvim`), Rust (`rustaceanvim` + `crates.nvim`), C/C++/CMake (`clangd` + `clangd_extensions.nvim` + `codelldb` if on `PATH`), Lua, SQL (`vim-dadbod-ui` + `blink.cmp` source, `db_ui_execute_on_save = 0`), Web/TS/JS (`vtsls`, `eslint_d`, `prettier`), LaTeX (`vimtex` with `zathura_simple` + `texlab`), PDF viewer (`rohit746/pdf-view.nvim` v0.8.0 + `<localleader>p` forward search), sessions (`persistence.nvim`), debugging (`nvim-dap` + `nvim-dap-ui` + `nvim-dap-python`), testing (`neotest` + `neotest-python`)
- **Treesitter**: `nvim-treesitter` (`main` branch) + `nvim-treesitter-context` + `nvim-treesitter-textobjects` (`main` branch for `mini.ai`); `:TSInstallAll` installs all 34 configured parsers

## Baselines (Ubuntu 24.04 VM, `NVIM v0.13.0`, Omarchy absent)
- `--startuptime` (5-run headless average, 53 active plugins): `30.6 ms` (`28.37`, `31.16`, `31.45`, `31.57`, `30.47 ms`)
- `checkhealth pdf-view` (in `tmux`): Neovim 0.13.0 OK, `termguicolors` OK, cell size OK; expected errors for missing `mutool` and `TERM_PROGRAM=tmux`
- Omarchy live-switch test (fake dir under `XDG_STATE_HOME/omarchy`): `catppuccin-mocha` (dark) → `gruvbox` (dark) → `flexoki` (`light.mode`, light) → `catppuccin-mocha` (dark) via `:OmarchyReload`, plus atomic dir swap watcher to `gruvbox`, `hackerman` unifying `bjarneo/aether.nvim` → `omacom/aether.nvim` (v3, single entry), and `bufferline` Monokai highlights (`0` keys outside `tokyonight`, `19` under `tokyonight-night`)
- Local verification pending on Fedora: Ghostty/Kitty graphics & transparency, Nerd Font glyphs, `mutool`/`synctex` interactive PDF viewing, `latexmk`, `:TSInstallAll`, `fd-find` for `venv-selector.nvim`, `debugpy`/`pytest`, and live LSP attachments

## Completed Phases (on `main`)

### Core, Theme, LSP & UI
- [x] Standalone `lazy.nvim` bootstrap (`defaults.lazy = true`, `checker = false`, `rocks = false`, `netrwPlugin` disabled) and central `lua/config/toggles.lua`
- [x] Core `options.lua`, `autocmds.lua`, and `keymaps.lua` (Space leader; which-key group declarations live in `lua/plugins/core.lua`)
- [x] Shared `lua/config/palette.lua` + `tokyonight.nvim` (`night`, `transparent = true`, `priority = 1000`)
- [x] `mini.icons`, `which-key.nvim` (helix preset), `gitsigns.nvim`, `flash.nvim`, `mini.ai` (+ `nvim-treesitter-textobjects`), `mini.pairs`, `mini.surround`, `ts-comments.nvim`
- [x] `lazydev.nvim`, `mason.nvim`, `mason-tool-installer.nvim`, native `vim.lsp.config`, `symbol-usage.nvim` (PR #8)
- [x] `nvim-treesitter` (`main`, 34 parsers via `:TSInstallAll`) + `nvim-treesitter-context`
- [x] `blink.cmp` + `friendly-snippets`, `conform.nvim`, `nvim-lint`
- [x] Python stack (`pyright`/`basedpyright`, `ruff` hover-off, `venv-selector.nvim`)
- [x] `snacks.nvim`, `bufferline.nvim`, `lualine.nvim`, `dropbar.nvim`, `noice.nvim`, `trouble.nvim`, `todo-comments.nvim`, `smear-cursor.nvim`
- [x] `persistence.nvim` session management and keymap fixes (PR #2, PR #3)
- [x] `vimtex`, Hyprland xkb reset, `codelldb` config, extra LSP servers (PR #6)
- [x] Markdown workflow: `live-preview.nvim`, `img-clip.nvim`, `bullets.vim`, math split (PR #9)
- [x] `nvim-dap` + `nvim-dap-ui` + `nvim-dap-python`; `neotest` + `neotest-python`
- [x] Phase 6: `rohit746/pdf-view.nvim` v0.8.0, removed `config/pdf.lua` and legacy PDF commands from `config/lazy.lua`, mapped `<localleader>p` in `tex` buffers, kept `zathura_simple` for VimTeX (PR #10)
- [x] Phase 7: Omarchy 3 & 4 support in `config/omarchy.lua`, all 13 theme plugins declared up front in `plugins/colorscheme.lua` with `lazy = true` & `cond = omarchy.is_present()`, unified `aether` v3, `require("lazy").load` before setup, `:OmarchyReload`, Monokai bufferline only under `tokyonight` (PR #13)

## Pending Phases
- [ ] Phase 8 (`feat/nvim-tools`): `yazi.nvim`, `nvim-dap-virtual-text`, `grug-far.nvim`, `iron.nvim` (Python REPL, `<leader>i` group)
- [ ] Phase 9 (`feat/nvim-extras`): `LuaSnip` v2 + `luasnip-latex-snippets.nvim`, `<leader>rr` file runner (`<leader>r` group), Treesitter folding & CLI-gated parser auto-install, `<leader>ug` & `<leader>uW` toggles
- [ ] Phase 10 (`chore/nvim-cleanup`): remove `nvim/.neoconf.json` and root `nvim.log`, ignore `*.log` in root `.gitignore`, remove `lazy.status` from `plugins/ui.lua`, rewrite `nvim/README.md`, generate `nvim/CHEATSHEET.md` from Neovim's reported maps, update `nvim/AGENTS.md`
