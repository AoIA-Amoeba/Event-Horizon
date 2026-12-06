#!/usr/bin/env bash
# Turn the display on/off through Hyprland 0.57's Lua IPC.
# Usage: DPMS.sh on|off
set -u

action="${1:-on}"
case "$action" in
    on|off) ;;
    *) echo "usage: $0 on|off" >&2; exit 2 ;;
esac

hyprctl eval "hl.dispatch(hl.dsp.dpms({ action = \"$action\" }))" >/dev/null 2>&1
