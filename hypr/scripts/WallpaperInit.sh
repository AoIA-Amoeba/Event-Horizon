#!/usr/bin/env bash
# Apply the wallpaper to every connected output.
# Tries awww, then swww, then hyprpaper; whichever is installed wins.
set -u

WALLPAPER="${WALLPAPER:-$HOME/.config/hypr/assets/backgrounds/jpg2-landscape.jpg}"
[ -f "$WALLPAPER" ] || exit 0

if command -v awww >/dev/null 2>&1; then
    pgrep -x awww-daemon >/dev/null 2>&1 || setsid -f awww-daemon >/dev/null 2>&1
    for _ in {1..50}; do
        awww query >/dev/null 2>&1 && break
        sleep 0.1
    done
    awww img "$WALLPAPER" --resize crop --transition-type outer \
        --transition-fps 60 --transition-duration 0.8 >/dev/null 2>&1
elif command -v swww >/dev/null 2>&1; then
    pgrep -x swww-daemon >/dev/null 2>&1 || setsid -f swww-daemon >/dev/null 2>&1
    for _ in {1..50}; do
        swww query >/dev/null 2>&1 && break
        sleep 0.1
    done
    swww img "$WALLPAPER" --transition-type outer --transition-duration 0.8 >/dev/null 2>&1
elif command -v hyprpaper >/dev/null 2>&1; then
    pgrep -x hyprpaper >/dev/null 2>&1 || setsid -f hyprpaper >/dev/null 2>&1
    sleep 0.6
    hyprctl hyprpaper wallpaper ",$WALLPAPER" >/dev/null 2>&1
fi
