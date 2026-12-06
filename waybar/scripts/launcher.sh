#!/usr/bin/env bash
# Toggle the Arch-blue application launcher.
set -u

if pgrep -x rofi >/dev/null 2>&1; then
    pkill -x rofi
    exit 0
fi

exec rofi \
    -show drun \
    -theme "$HOME/.config/rofi/arch-launcher.rasi"
