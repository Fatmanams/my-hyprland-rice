# my-hyprland-rice

Hyprland desktop config (Lua config format) with Waybar, Ghostty, fish, Neovim (LazyVim), Yazi, rofi and fastfetch. Colors follow Tokyo Night.

## What is where

| Folder | Config for | Goes to |
|---|---|---|
| `hypr/` | Hyprland (`hyprland.lua`) and the wallpaper script `randwall.sh` | `~/.config/hypr` |
| `waybar/` | Waybar bar, style, and the animated cat in `scripts/` (fonts in `scripts/fonts/`) | `~/.config/waybar` |
| `ghostty/` | Terminal (`config.ghostty`) | `~/.config/ghostty` |
| `fish/` | Shell config and functions (`y` opens Yazi and follows the folder) | `~/.config/fish` |
| `nvim/` | LazyVim setup | `~/.config/nvim` |
| `yazi/` | File manager | `~/.config/yazi` |
| `rofi/` | Launcher theme | `~/.config/rofi` |
| `fastfetch/` | System info | `~/.config/fastfetch` |
| `wallpaper/` | Wallpapers | `~/.config/wallpaper` |

## Install

Back up your existing configs first, then link each folder:

```sh
git clone https://github.com/Fatmanams/my-hyprland-rice.git ~/my-hyprland-rice
cd ~/my-hyprland-rice

for d in hypr waybar ghostty fish nvim rofi yazi fastfetch; do
    [ -e ~/.config/$d ] && mv ~/.config/$d ~/.config/$d.bak
    ln -s "$PWD/$d" ~/.config/$d
done
ln -s "$PWD/wallpaper" ~/.config/wallpaper

# Waybar cat fonts
mkdir -p ~/.local/share/fonts
cp waybar/scripts/fonts/*.ttf ~/.local/share/fonts/ && fc-cache -f

# Yazi flavor (pinned in yazi/package.toml)
ya pkg install
```

## Migration notes (v2026.12)

If updating from an older version, note these breaking changes:

- **Ghostty**: Config file renamed from `~/.config/ghostty/config` to `~/.config/ghostty/config.ghostty` (Ghostty 1.4+). Delete the old `config` file if it exists.
- **Rofi**: Theme is now a standalone `config.rasi` (no longer imports `android_notification.rasi`). Remove any old `@theme` lines from your rofi config.
- **Waybar**: Battery and Network modules are now enabled by default. If you previously disabled them, re-add `"battery"` and `"network"` to `modules-right` in `waybar/config.jsonc`.
- **Wallpapers**: Now requires `awww` package (`awww-daemon` restores last wallpaper on login). Ensure `awww` is installed.
- **Hyprland**: `hyprland.lua` now exports `XDG_CURRENT_DESKTOP` to D-Bus/systemd for polkit agent. Volume keys use `wpctl` (WirePlumber) instead of `pamixer`. Logout uses Lua dispatcher `hl.dsp.exit()`.
- **File manager**: `yazi` is now the default file manager (replaces `thunar`). Opens in Ghostty via `SUPER+E` and as scratchpad via `SUPER+SHIFT+E`.
- **Shell prompt**: `starship` is now initialized in fish for a modern prompt.
- **Yazi**: Shows hidden files by default (`show_hidden = true`). Toggle with `.` in yazi.
- **Window transparency**: Active window opacity 0.92, inactive 0.88 (was 1.0/0.9). Adjust in `hypr/hyprland.lua` if needed.
- **Keyboard**: Arabic layout added (`us,ara` with `Alt+Shift` toggle).

## Packages

| For | You need |
|---|---|
| Session | `hyprland` (with Lua config support), `waybar`, `awww`, `hyprpolkitagent`, `dbus`, `ghostty` 1.2.3+, `fish`, `starship` |
| Launchers | `hyprlauncher` (`SUPER+R`), `fuzzel` (`ALT+Space`), `rofi` (`SUPER+D`); use whichever you like |
| Apps | `yazi`, `pavucontrol` (Waybar volume click), `neovim` (LazyVim needs 0.11.2+) |
| Audio and media | `wireplumber` (`wpctl`), `playerctl` |
| Screenshots | `grim`, `slurp`, `satty`, `wl-clipboard` |
| Fonts | JetBrainsMono Nerd Font (terminal, rofi), Iosevka Nerd Font (Waybar), Waycat and Skulltype (included) |
| Yazi previews | `ffmpeg`, `poppler`, `ImageMagick`, `7zip` |
| Optional | `fastfetch` (the call in `fish/config.fish` is commented out) |

## Keybinds (`SUPER` is the main modifier)

| Keys | Action |
|---|---|
| `SUPER+Q` / `C` / `M` | Terminal / close window / log out |
| `SUPER+E` / `SHIFT+E` | Yazi in terminal (file manager) / Yazi scratchpad |
| `SUPER+R` / `D`, `ALT+Space` | hyprlauncher / rofi, fuzzel |
| `SUPER+V` / `P` / `J` | Toggle floating / pseudo-tile / toggle split |
| `SUPER+arrows` | Move focus |
| `SUPER+1..0`, `SUPER+SHIFT+1..0` | Go to / move window to workspace |
| `SUPER+S`, `SUPER+SHIFT+S` | Scratchpad workspace / move window to it |
| `SUPER+SHIFT+W` | New random wallpaper |
| `Print`, `SHIFT+Print`, `CTRL+Print`, `ALT+Z` | Screenshots (copy / save / annotate) |
| `ALT+[` and `ALT+]`, media keys | Volume, playback |

## Wallpapers

`awww-daemon` restores the last wallpaper on login by itself. `hypr/randwall.sh --if-unset` only picks a random image from `~/.config/wallpaper` on the very first run, and `SUPER+SHIFT+W` picks a new one. `randwall.sh FILE` sets a specific image.

## Local settings and secrets

Do not commit `fish/fish_variables`: fish writes every exported universal variable there. Put machine-specific values in `~/.config/fish/conf.d/local.fish`, which is git-ignored. For example, the Dadbod plugin in Neovim reads `MYSQL_URL`:

```fish
set -gx MYSQL_URL "mysql://user:password@127.0.0.1:3306/dbname"
```

## Credits and licenses

MIT (see `LICENSE`). Included third-party pieces: the Tokyo Night Yazi flavor, the Alabaster palette in `ghostty/config.ghostty` (Nikita Prokopov, MIT), the Waycat and Skulltype fonts and scripts in `waybar/scripts/` (see its README), and the LazyVim starter in `nvim/` (Apache-2.0, `nvim/LICENSE`).