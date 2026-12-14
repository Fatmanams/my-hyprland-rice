#!/usr/bin/env bash
# ~/.config/hypr/randwall.sh
# Set a wallpaper with awww.
#   randwall.sh              random image from $WALL_DIR (default ~/.config/wallpaper)
#   randwall.sh FILE         that specific image
#   randwall.sh --if-unset   at login: set a random one only if awww is not already
#                            showing an image (awww-daemon restores the last one itself)
set -euo pipefail

WALL_DIR="${WALL_DIR:-$HOME/.config/wallpaper}"

if_unset=0
if [ "${1:-}" = "--if-unset" ]; then
    if_unset=1
    shift
fi

daemon_up() { awww query >/dev/null 2>&1; }

# Wait up to ~5 s for the daemon (hyprland.lua starts it just before this script).
for _ in $(seq 1 50); do
    daemon_up && break
    sleep 0.1
done
# Still not running (for example when the script is run by hand)? Start it.
if ! daemon_up; then
    awww-daemon >/dev/null 2>&1 &
    for _ in $(seq 1 20); do
        daemon_up && break
        sleep 0.1
    done
fi
daemon_up || { echo "randwall: awww-daemon is not running" >&2; exit 1; }

if [ "$if_unset" -eq 1 ]; then
    # Give the daemon up to ~2 s to restore the previous wallpaper before deciding.
    for _ in $(seq 1 20); do
        if awww query 2>/dev/null | grep -q 'image:'; then
            exit 0
        fi
        sleep 0.1
    done
fi

if [ "$#" -ge 1 ]; then
    file="$1"
    [ -f "$file" ] || { echo "randwall: no such file: $file" >&2; exit 1; }
else
    [ -d "$WALL_DIR" ] || { echo "randwall: $WALL_DIR does not exist" >&2; exit 1; }
    mapfile -d '' files < <(find "$WALL_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) -print0)
    if [ "${#files[@]}" -eq 0 ]; then
        echo "randwall: no images in $WALL_DIR" >&2
        exit 1
    fi
    file="${files[RANDOM % ${#files[@]}]}"
fi

exec awww img "$file"
