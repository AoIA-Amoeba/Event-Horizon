#!/usr/bin/env bash
# Native Hyprland scratchpads (no pyprland needed).
# The window is spawned on a per-name special workspace by a window rule in
# rice.lua; this script only spawns it lazily and toggles that workspace.
set -u

name="${1:-term}"
case "$name" in
    term)  cmd=(kitty --class scratch-term) ;;
    btop)  cmd=(kitty --class scratch-btop -e btop) ;;
    music) cmd=(kitty --class scratch-music -e ncmpcpp) ;;
    *)     echo "usage: $0 term|btop|music" >&2; exit 2 ;;
esac

class="scratch-$name"
ws="S-$name"

if ! hyprctl clients -j 2>/dev/null | grep -q "\"class\": \"$class\""; then
    setsid -f "${cmd[@]}" >/dev/null 2>&1
    for _ in $(seq 1 20); do
        sleep 0.15
        hyprctl clients -j 2>/dev/null | grep -q "\"class\": \"$class\"" && break
    done
fi

hyprctl eval "hl.dispatch(hl.dsp.workspace.toggle_special(\"$ws\"))" >/dev/null 2>&1
