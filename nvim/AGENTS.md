# AGENTS.md: Neovim config

Guide for coding agents working in `nvim/`. Paths below are relative to `nvim/`.

## What this is

A hand-built Neovim config (not LazyVim) using lazy.nvim. Main target: Linux (Fedora),
Ghostty, Hyprland. It is used for Python, C/C++, Rust, web, SQL (MySQL in Docker),
LaTeX and Markdown. Keep Omarchy theme support working.

## Rules

1. Explain your plan and wait for approval before changing anything.
2. Branch from an up-to-date `main` and open a PR. Never push to `main`.
3. Change only `nvim/` unless the task names another file.
4. Never run `:Lazy update` or `:Lazy sync`. In `lazy-lock.json`, keep only lines for
   plugins the task adds or removes.
5. Before adding a plugin, say why, check that it is maintained, and pin a release
   at least two weeks old if it has releases.
6. Reproduce a bug before fixing it, then show it fixed.
7. If the code does not match the task, stop and say so.
8. PR body: a table of change, test, result. State what you could not test.
9. If you add, move or remove a file or key group, update this guide in the same PR.
10. Never run `sudo`. List the system packages needed and wait.

## Structure

| Path | Holds |
|---|---|
| `init.lua` | Entry point, loads `config.lazy` |
| `lua/config/lazy.lua` | Leader keys, lazy.nvim bootstrap, plugin import |
| `lua/config/options.lua` | Editor options |
| `lua/config/keymaps.lua` | General keys not owned by a plugin |
| `lua/config/autocmds.lua` | Autocommands |
| `lua/config/toggles.lua` | On/off switches for animations and visuals |
| `lua/config/palette.lua` | Monokai colors |
| `lua/config/omarchy.lua` | Follows the Omarchy theme, live reload, transparency |
| `lua/plugins/core.lua` | which-key, gitsigns, icons |
| `lua/plugins/coding.lua` | flash, mini.ai, mini.pairs, mini.surround, comments |
| `lua/plugins/completion.lua` | blink.cmp and snippets |
| `lua/plugins/lsp.lua` | Mason, language servers, LSP keys |
| `lua/plugins/lang.lua` | Python venv, Markdown, Rust, Cargo, C/C++, LaTeX |
| `lua/plugins/formatting.lua` | conform and nvim-lint |
| `lua/plugins/treesitter.lua` | Parsers, highlighting, context |
| `lua/plugins/debug.lua` | nvim-dap |
| `lua/plugins/test.lua` | neotest |
| `lua/plugins/dadbod.lua` | Database UI and SQL completion |
| `lua/plugins/session.lua` | Session saving and restoring (persistence.nvim) |
| `lua/plugins/dashboard.lua` | All of snacks.nvim: dashboard, explorer, picker, images |
| `lua/plugins/ui.lua` | lualine, dropbar, noice, trouble, todo comments, cursor |
| `lua/plugins/bufferline.lua` | Buffer tabs |
| `lua/plugins/pdf.lua` | PDF viewer (pdf-view.nvim) and TeX forward search |
| `lua/plugins/tools.lua` | yazi, grug-far search/replace, iron.nvim Python REPL |
| `lua/plugins/colorscheme.lua` | Tokyo Night, Monokai overrides, Omarchy theme specs |

## Conventions

- Format Lua with `stylua` (2 spaces, 120 columns, see `stylua.toml`).
- Plugins are lazy by default. Give each a trigger (`event`, `ft`, `keys`, `cmd`)
  unless it must be ready at startup.
- One concern per file in `lua/plugins/`. Every key mapping needs a `desc`.
- Key groups: `<leader>` + `b` buffer, `c` code, `d` debug, `f` file, `g` git,
  `gh` hunks, `i` repl, `m` markdown, `q` session, `r` run, `s` search, `t` test, `u` toggles, `w` windows,
  `x` diagnostics, `<tab>` tabs. `gs` is surround. Check `:verbose map <key>`
  and which prefixes share it before adding a key.
- A missing external tool must not raise an error at startup or on file open.

## Testing

Test the branch copy, not `~/.config/nvim`. From the repo root:

```bash
nv() { env XDG_CONFIG_HOME="$(git rev-parse --show-toplevel)" XDG_DATA_HOME=/tmp/nv/data \
  XDG_STATE_HOME=/tmp/nv/state XDG_CACHE_HOME=/tmp/nv/cache nvim "$@"; }
nv --headless "+Lazy! restore" +qa
git diff nvim/lazy-lock.json   # a fresh restore rewrites it: undo unintended changes
```

Test behavior in a real UI (tmux). `--headless` never fires `VeryLazy`.

## Traps

- Autocommands that act on files opened from the shell must be registered after
  `require("lazy").setup` and before those files load, not on `VeryLazy`.
- Some nvim-lspconfig servers define `cmd` as a function (jsonls, html, cssls,
  yamlls). Check their binary by name.
- pyright, basedpyright and clangd give no LSP code lens.
- VimTeX should not be lazy-loaded.
- In Dadbod UI query buffers, saving runs the query unless
  `vim.g.db_ui_execute_on_save = 0`.
- Omarchy can switch to any theme while Neovim is open, so every theme plugin
  must already be declared.
