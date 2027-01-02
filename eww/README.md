# Eww HUD

From [pewdiepie-archdaemon/dionysus](https://github.com/pewdiepie-archdaemon/dionysus), adapted for Fedora. See `LICENSE`.

Needs: eww, jq, lm_sensors, curl, cava, and nvidia-smi for GPU stats.

Install (when `~/.config/eww` does not exist yet), from the repo root:

    cp -r eww ~/.config/eww
    ~/.config/eww/autostart-eww.sh

- Window positions were made for the author's laptop and may need adjusting.
- Set `EWW_IFACE` to override the detected network interface.
- The visualizer uses a cava config; run `fetch-dionysus.sh` to get the author's.
