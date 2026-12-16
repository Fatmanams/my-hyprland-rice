# Neovim Config Cheatsheet

> **Leader**: `Space` | **Local Leader**: `\`

---

## 🎨 UI Toggles (`<leader>u*`)

| Key | Action |
|-----|--------|
| `<leader>ua` | Toggle ALL animations |
| `<leader>uA` | Toggle cursor smear trail |
| `<leader>us` | Toggle smooth scroll |
| `<leader>uw` | Toggle window animations |
| `<leader>ut` | Cycle transparency: floating → none → full |
| `<leader>uI` | Toggle indent guides |
| `<leader>uR` | Toggle rainbow delimiters |
| `<leader>uT` | Toggle TODO comments |
| `<leader>uB` | Toggle winbar/breadcrumbs |
| `<leader>uf` | Toggle autoformat on save |
| `<leader>uz` | Toggle zen mode |
| `<leader>uZ` | Toggle zen zoom |
| `<leader>up` | Toggle precognition (ghost keys) |
| `<leader>uP` | Peek precognition |
| `<leader>uh` | Toggle hardtime (habit warnings) |
| `<leader>uC` | Show all toggles popup |

---

## 📁 File Explorer (`<leader>e*`)

| Key | Action |
|-----|--------|
| `<leader>e` | Toggle explorer (root dir) |
| `<leader>E` | Toggle explorer (cwd) |
| `<leader>ge` | Git status explorer |
| `<leader>be` | Buffer explorer |

---

## 🔍 Find / Search (`<leader>f*`)

| Key | Action |
|-----|--------|
| `<leader><leader>` / `<leader>ff` | Find files |
| `<leader>fF` | Find all files (hidden/ignored) |
| `<leader>fr` | Recent files |
| `<leader>fb` | Buffers |
| `<leader>fg` | Grep |
| `<leader>fG` | Grep all (hidden/ignored) |
| `<leader>fw` | Grep word under cursor |
| `<leader>fs` | LSP symbols (current file) |
| `<leader>fS` | LSP workspace symbols |
| `<leader>fd` | Diagnostics (workspace) |
| `<leader>fD` | Diagnostics (current buffer) |
| `<leader>fc` | Commands |
| `<leader>fk` | Keymaps |
| `<leader>fh` | Help pages |
| `<leader>fm` | Man pages |
| `<leader>fC` | Colorschemes |
| `<leader>fn` | Neovim config files |

---

## 🌿 Git (`<leader>g*`)

| Key | Action |
|-----|--------|
| `<leader>gg` | LazyGit |
| `<leader>gG` | LazyGit Config |
| `<leader>gf` | LazyGit Current File |
| `<leader>gd` | Diffview Open |
| `<leader>gD` | Diffview Close |
| `<leader>gh` | Diffview File History |
| `<leader>gH` | Diffview Current File History |
| `<leader>gc` | Git Log |
| `<leader>gC` | Git Log Line |
| `<leader>gs` | Git Status |
| `<leader>gb` | Git Branches |

---

## ⚡ LSP (`<leader>c*`)

| Key | Action |
|-----|--------|
| `K` | Hover documentation |
| `gK` | Signature help |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gr` | References |
| `gi` | Implementations |
| `gt` | Type definitions |
| `<leader>ca` | Code action |
| `<leader>cr` | Incremental rename |
| `<leader>cf` | Format buffer |
| `<leader>cl` | Code lens |
| `<leader>cd` | Line diagnostics |
| `[d` / `]d` | Prev/Next diagnostic |
| `[e` / `]e` | Prev/Next error |

---

## 🐛 Debug (`<leader>d*`)

| Key | Action |
|-----|--------|
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Conditional breakpoint |
| `<leader>dc` | Continue |
| `<leader>dC` | Run to cursor |
| `<leader>di` | Step into |
| `<leader>dj` | Step over |
| `<leader>dk` | Step out |
| `<leader>dr` | Toggle REPL |
| `<leader>dl` | Run last |
| `<leader>dt` | Terminate |
| `<leader>du` | Toggle DAP UI |
| `<leader>de` | Evaluate (normal/visual) |
| `<leader>cv` | Select Python venv |

---

## 🧪 Tests (`<leader>t*`)

| Key | Action |
|-----|--------|
| `<leader>tr` | Run nearest test |
| `<leader>tf` | Run file tests |
| `<leader>td` | Debug nearest test |
| `<leader>ts` | Test summary |
| `<leader>to` | Test output |
| `<leader>tp` | Test output panel |

---

## ⚓ Harpoon (`<leader>h*`)

| Key | Action |
|-----|--------|
| `<leader>ha` | Add file |
| `<leader>hh` | Harpoon menu |
| `<leader>h1`-`<leader>h4` | Select file 1-4 |
| `<leader>hp` / `<leader>hn` | Prev/Next |

---

## 📝 Editing & Navigation

| Key | Action |
|-----|--------|
| `<leader>w` | Save |
| `<leader>q` / `<leader>Q` | Quit / Quit all |
| `<C-h/j/k/l>` | Window navigation |
| `<C-Up/Down/Left/Right>` | Resize windows |
| `<A-j/k>` | Move line up/down |
| `<S-h/l>` | Prev/Next buffer |
| `<leader>bd` | Delete buffer |
| `s` / `S` | Flash jump / Flash treesitter |
| `<leader>sr` | Search & Replace (grug-far) |

---

## 🎯 Learning Aids

| Key | Action |
|-----|--------|
| `<leader>up` | Toggle precognition (ghost keys for motions) |
| `<leader>uh` | Toggle hardtime (warns on bad habits) |
| `<leader>?` | Buffer keymaps (which-key) |
| `<leader>w?` | All keymaps (which-key) |

---

## 🖥️ Terminal & Misc

| Key | Action |
|-----|--------|
| `<leader>tt` | Terminal |
| `<leader>tg` | LazyGit terminal |
| `<leader>.` | Scratch buffer |
| `<leader>S` | Select scratch buffer |
| `<leader>uu` | UndoTree |
| `<leader>;` | Pick from winbar |
| `<leader>z` | Zen mode |

---

## 🔧 Language-Specific

| Language | LSP | Format | Lint | Debug | Extra |
|----------|-----|--------|------|-------|-------|
| **Python** | pyright + ruff | ruff | ruff | debugpy | venv-selector, neotest |
| **C/C++** | clangd | clang-format | clang-tidy | codelldb | — |
| **Rust** | rust-analyzer | rustfmt | clippy | codelldb | rustaceanvim |
| **Go** | gopls | gofumpt + goimports | golangci-lint | delve | neotest |
| **JS/TS** | vtsls | prettier | eslint_d | js-debug | — |
| **Lua** | lua_ls | stylua | selene | local-lua | lazydev |

---

## 🎨 Visual Features Enabled

- **Colorscheme**: Tokyo Night "night" + Monokai syntax
- **Statusline**: lualine with git, diagnostics, LSP status
- **Icons**: mini.icons (Nerd Font)
- **Indent guides**: ibl with scope highlighting (blue)
- **Rainbow delimiters**: 7 Monokai/Tokyo Night colors
- **TODO highlights**: FIX/TODO/HACK/WARN/PERF/NOTE/TEST
- **Color preview**: nvim-colorizer (hex/RGB/HSL/Tailwind)
- **Semi-transparent**: Floating windows only (LSP hover, picker, notifications)
- **Animations**: smooth scroll, cursor smear, window open/close/resize
- **Rounded borders**: All floating windows
- **Winbar**: dropbar.nvim (LSP/treesitter breadcrumbs)
- **Dashboard**: snacks.dashboard with custom ASCII

---

## 📦 Plugin Manager

- **lazy.nvim** with cherry-picked LazyVim modules
- All custom plugins lazy-loaded (`event`/`cmd`/`keys`/`ft`)
- Startup target: < 80ms

---

## 🔄 Toggle Commands (Command Mode)

| Command | Action |
|---------|--------|
| `:ToggleAnimations` | Toggle all animations |
| `:ToggleTransparency` | Cycle transparency mode |
| `:ShowToggles` | Show all toggles popup |
| `:FormatToggle` | Toggle autoformat on save |