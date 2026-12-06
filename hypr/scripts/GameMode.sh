#!/usr/bin/env bash
# Game mode: disable animations, shadows, blur, gaps and rounding.
# Restoring simply reloads the real config so Settings overrides win again.
set -u

state=$(hyprctl getoption animations:enabled | awk 'NR==1{print $2}')

if [ "$state" = "true" ]; then
    hyprctl eval 'hl.config({ animations = { enabled = false }, decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0 }, general = { gaps_in = 0, gaps_out = 0, border_size = 1 } })' >/dev/null 2>&1
    notify-send -u low "Gamemode" "enabled"
else
    hyprctl reload >/dev/null 2>&1
    "$HOME/.config/hypr/scripts/WallpaperInit.sh" >/dev/null 2>&1
    notify-send -u normal "Gamemode" "disabled"
fi
