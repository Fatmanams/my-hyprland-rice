# Neovim Keymap Cheat Sheet

Leader: `<Space>` · LocalLeader: `\` · Discover buffer maps anytime with `<leader>?`.

## Core & Navigation
| Key | Action |
| --- | --- |
| `<C-h/j/k/l>` | Move between splits |
| `<C-Arrows>` | Resize split |
| `<A-j/k>` | Move line / selection down or up |
| `<C-s>` | Save file |
| `<Esc>` | Clear search highlight |
| `s` / `S` | Flash jump / Flash treesitter |
| `gsa` / `gsd` / `gsr` | Surround add / delete / replace (`gsf`, `gsF`, `gsh`, `gsn`) |
| `<leader>-` / `<leader>\|` / `<leader>wd` | Split below / split right / close window |
| `<leader>l` / `<leader>qq` | Open Lazy / Quit all |

## Files, Explorer & Search (`snacks.nvim`)
| Key | Action |
| --- | --- |
| `<leader>e` / `<leader>E` | Explorer sidebar (root / cwd) |
| `<leader><space>` | Smart find files |
| `<leader>ff` / `<leader>fg` / `<leader>fr` / `<leader>fc` | Find files / grep / recent / config files |
| `<leader>fb` / `<leader>fn` | Open buffers / new file |
| `<leader>sg` / `<leader>sw` / `<leader>sb` | Grep / grep word / buffer lines |
| `<leader>sd` / `<leader>sh` / `<leader>sk` / `<leader>sC` | Diagnostics / help / keymaps / commands |
| `<leader>ss` / `<leader>st` | LSP symbols / search TODOs |
| `<leader>ft` / `<C-/>` | Floating terminal / toggle terminal |

## Buffers & Breadcrumbs
| Key | Action |
| --- | --- |
| `<S-h>` / `<S-l>` or `[b` / `]b` | Prev / next buffer |
| `[B` / `]B` | Move buffer prev / next |
| `<leader>bb` / `<leader>bj` / `<leader>bp` | Alternate buffer / pick / pin |
| `<leader>bd` / `<leader>bo` / `<leader>bD` | Delete buffer / others / buffer & window |
| `<leader>br` / `<leader>bl` / `<leader>bP` | Close right / left / non-pinned |
| `<leader>;` / `[;` / `];` | Dropbar pick / context start / next context |

## LSP, Code, Format & Python
| Key | Action |
| --- | --- |
| `gd` / `gD` / `gr` / `gI` / `gy` | Def / decl / refs / impl / type def |
| `K` / `gK` / `<C-k>` (insert) | Hover docs / signature help |
| `<leader>ca` / `<leader>cA` / `<leader>cr` | Code action / source action / rename |
| `<leader>cf` / `<leader>cF` | Format buffer / injected langs (`conform.nvim`) |
| `<leader>cd` / `[d` / `]d` / `[e` / `]e` / `[w` / `]w` | Line diag / jump diag / error / warn |
| `<leader>cm` / `<leader>cv` | Mason / Select Python venv (`ft=python`) |
| `<leader>ch` | Switch source/header (C/C++) |
| `<leader>cR` / `<leader>dr` | Rust code action / debuggables (`ft=rust`) |
| `<leader>D` | Toggle SQL DB UI (`vim-dadbod-ui`) |

## PDF Viewer (`lua/config/pdf.lua`)
Opening any `*.pdf` opens it in the viewer (image mode via `pdftoppm` + `snacks.image` in Ghostty/Kitty; automatic text-mode fallback via `pdftotext` elsewhere).

| Command / Key | Action |
| --- | --- |
| `:PdfView [file]` / `:PdfViewText [file]` / `:PdfPage <n>` | Open PDF (auto or text mode) / jump to page |
| `]p` / `[p` or `<PageDown>` / `<PageUp>` | Next / prev page (both modes) |
| `j` / `k` / `<Down>` / `<Up>` / `gg` / `G` | Turn / jump pages (image mode; scrolls in text mode) |
| `p` | Prompt to jump to page number |
| `t` | Toggle image / text mode |
| `+` / `=` / `-` | Increase / decrease render DPI (75–300, default 150) |
| `0` | Reset render DPI (image mode; start-of-line in text mode) |
| `r` | Reload PDF (forces fresh render) |
| `o` / `i` / `q` | Open externally / show info / close viewer |

## Diagnostics, Lists & Noice
| Key | Action |
| --- | --- |
| `<leader>xx` / `<leader>xX` | Trouble diagnostics (workspace / buffer) |
| `<leader>cs` / `<leader>cS` | Trouble symbols / LSP refs & defs |
| `<leader>xt` / `<leader>xT` / `]t` / `[t` | Trouble TODOs / jump TODO |
| `<leader>xq` / `<leader>xl` / `[q` / `]q` | Quickfix / loclist / jump qf |
| `<leader>snl` / `<leader>snh` / `<leader>sna` / `<leader>snd` | Noice last / history / all / dismiss |
| `<leader>n` / `<leader>un` | Notification history / dismiss |

## Git (`gitsigns.nvim` + `snacks`)
| Key | Action |
| --- | --- |
| `]h` / `[h` / `]H` / `[H` | Next / prev / last / first hunk |
| `<leader>ghs` / `<leader>ghr` / `<leader>ghu` | Stage / reset / undo stage hunk |
| `<leader>ghS` / `<leader>ghR` | Stage / reset buffer |
| `<leader>ghp` / `<leader>ghb` / `<leader>ghB` | Preview inline / blame line / blame buffer |
| `<leader>ghd` / `<leader>ghD` | Diff this / diff `~` |
| `<leader>gg` / `<leader>gl` / `<leader>gf` / `<leader>gs` / `<leader>gB` | Lazygit / log / file history / status / browse |

## UI & Effect Toggles (`lua/config/toggles.lua`)
| Key | Action |
| --- | --- |
| `<leader>ua` | Toggle all animations |
| `<leader>uS` | Toggle smooth scroll (`snacks.scroll`) |
| `<leader>uC` | Toggle cursor smear (`smear-cursor.nvim`) |
| `<leader>uT` | Toggle transparency (works across Omarchy themes) |
| `<leader>ut` / `<leader>um` | Toggle treesitter-context / render-markdown |
| `<leader>uf` / `<leader>uh` / `<leader>ud` | Toggle autoformat / inlay hints / diagnostics |
| `<leader>uw` / `<leader>us` / `<leader>ul` / `<leader>uL` | Toggle wrap / spell / line nums / rel nums |

## Debug (`nvim-dap`) & Tests (`neotest`)
| Key | Action |
| --- | --- |
| `<leader>db` / `<leader>dB` | Toggle / conditional breakpoint |
| `<leader>dc` / `<leader>dC` / `<leader>dl` | Run/continue / run to cursor / run last |
| `<leader>di` / `<leader>dO` / `<leader>do` | Step into / over / out |
| `<leader>du` / `<leader>de` / `<leader>dr` / `<leader>dt` | DAP UI / eval / REPL / terminate |
| `<leader>dPt` / `<leader>dPc` | Debug Python method / class |
| `<leader>tt` / `<leader>tT` / `<leader>tr` / `<leader>tl` | Run file / all / nearest / last test |
| `<leader>ts` / `<leader>to` / `<leader>tO` / `<leader>tw` / `<leader>td` | Summary / output / panel / watch / debug test |

## First-Run Commands on Fedora / Windows
- `:TSInstallAll` — installs all configured Treesitter parsers (requires C compiler / `tree-sitter` CLI)
- `:Mason` — install LSP servers/formatters/linters (`pyright`, `ruff`, `clangd`, `stylua`, `prettier`, `debugpy`, etc.)
- Install `fd-find` (`fd` or `fdfind`) for `venv-selector.nvim`
