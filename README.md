# my-hyprland-rice

My personal dotfiles for a Wayland desktop.

The main desktop is Hyprland. It uses a Lua config (`hypr/hyprland.lua`).
The repo also holds a MangoWM config (`mango/config.toml`). That config is a
draft that was not tested on a live MangoWM session.

The setup uses a dark theme (Tokyo Night):

- **fish** is the shell, with a **Starship** prompt.
- **Ghostty** is the terminal.
- **Hyprland** is the compositor.
- **Waybar** is the status bar.
- **Rofi** is the app launcher.
- **Yazi** is the file manager (it runs inside Ghostty).
- **Neovim** is the editor (LazyVim setup).
- **Fastfetch** shows system info.
- **awww** sets the wallpaper from `wallpaper/`.

## Layout

Each folder links to `~/.config/<name>`:

| Folder | Link target | Contains |
| --- | --- | --- |
| `fish/` | `~/.config/fish/` | Fish config and functions (`y`, `phonecam`) |
| `ghostty/` | `~/.config/ghostty/` | Ghostty terminal config |
| `hypr/` | `~/.config/hypr/` | Hyprland Lua config and `randwall.sh` |
| `mango/` | `~/.config/mango/` | MangoWM TOML config (draft) |
| `waybar/` | `~/.config/waybar/` | Waybar config, style, and scripts |
| `rofi/` | `~/.config/rofi/` | Rofi theme |
| `yazi/` | `~/.config/yazi/` | Yazi config, theme, keymap, flavor |
| `nvim/` | `~/.config/nvim/` | Neovim / LazyVim config |
| `fastfetch/` | `~/.config/fastfetch/` | Fastfetch config |
| `wallpaper/` | `~/.config/wallpaper/` | Wallpaper images for `randwall.sh` |

The configs use full `~/.config/...` paths. The links must use these names.

## Programs needed

### Desktop

- `hyprland` (with Lua config support for `hypr/hyprland.lua`)
- `mangowm` (optional, for the draft `mango/config.toml`)
- `waybar` (built with `-Dexperimental=true` for the `ext/workspaces` module)
- `rofi`
- `awww` and `awww-daemon` (wallpaper daemon)
- `hyprpolkitagent` (polkit agent started at login)
- `dbus-update-activation-environment` (from `dbus`)

### Shell and terminal

- `fish`
- `starship`
- `ghostty`
- `scrcpy` (for the `phonecam` fish function)
- `neovim` and `git` (LazyVim installs its plugins on first start)

### File manager

- `yazi`
- `ffmpeg`, `poppler`, `ImageMagick`, `7zip` (preview helpers for Yazi)

### System tools and keys

- `grim`, `slurp`, `wl-clipboard`, `satty` (screenshots)
- `wpctl` (from `wireplumber`) and `pavucontrol`
- `playerctl` (media keys)
- `fastfetch`
- `bc` (only for `waybar/scripts/skull.sh`; that script is not used by the
  current Waybar config)

### Fonts

- `JetBrainsMono Nerd Font` (terminal and Rofi)
- `Waycat.ttf` and `Skulltype.ttf` from `waybar/scripts/fonts/`

## Install

### 1. Back up your current configs

The links below replace the folders in `~/.config`. Move any folder you want
to keep before you link:

```sh
mkdir -p ~/.config
for d in fastfetch fish ghostty hypr mango nvim rofi wallpaper waybar yazi; do
    [ -e "$HOME/.config/$d" ] && mv "$HOME/.config/$d" "$HOME/.config/$d.backup"
done
```

If a backup already exists, `mv` will fail. Move it away first.

### 2. Link the folders

Run these commands in the repo folder:

```sh
mkdir -p ~/.config
for d in fastfetch fish ghostty hypr mango nvim rofi wallpaper waybar yazi; do
    ln -s "$PWD/$d" "$HOME/.config/$d"
done
```

### 3. Make the scripts executable

```sh
chmod +x ~/.config/hypr/randwall.sh \
         ~/.config/waybar/scripts/catloop.sh \
         ~/.config/waybar/scripts/skull.sh
```

### 4. Optional steps

- Make fish your login shell: `chsh -s "$(command -v fish)"`.
- Put machine-specific settings and secrets (for example `MYSQL_URL` for the
  Neovim Dadbod plugin) in `~/.config/fish/conf.d/local.fish`. Git ignores
  this file.
- Re-login or start Hyprland. Waybar, `awww-daemon`, and the wallpaper start
  from the Hyprland config.

## Notes

- `hypr/randwall.sh` picks a random image from `~/.config/wallpaper`. Set
  `WALL_DIR` to use another folder.
- `wallpaper/starwars.png` is about 17 MB. It makes most of the repo size.
- `mango/config.toml` follows the MangoWM docs, but it is untested. Check it
  on a MangoWM install with `mango -c ~/.config/mango/config.toml -p`.
  MangoWM prefers `config.conf` over `config.toml` if both exist.
- The repo license is in `LICENSE`.
