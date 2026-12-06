#!/usr/bin/env bash
# Show desktop / restore: move every visible window to special:minimized.
# Hyprland 0.57 ignores legacy `hyprctl dispatch`, so this drives the Lua API.
set -u

mapfile -t visible < <(hyprctl clients -j \
    | jq -r '.[] | select(.workspace.id != -99) | .address')

if ((${#visible[@]} > 0)); then
    for addr in "${visible[@]}"; do
        hyprctl eval "hl.dispatch(hl.dsp.focus({ window = \"address:$addr\" }))" >/dev/null 2>&1
        hyprctl eval 'hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized" }))' >/dev/null 2>&1
    done
else
    # Nothing visible: bring the hidden windows back to workspace 1.
    hyprctl eval 'hl.dispatch(hl.dsp.workspace.toggle_special("minimized"))' >/dev/null 2>&1
    mapfile -t hidden < <(hyprctl clients -j \
        | jq -r '.[] | select(.workspace.id == -99) | .address')
    for addr in "${hidden[@]}"; do
        hyprctl eval "hl.dispatch(hl.dsp.focus({ window = \"address:$addr\" }))" >/dev/null 2>&1
        hyprctl eval 'hl.dispatch(hl.dsp.window.move({ workspace = 1 }))' >/dev/null 2>&1
    done
    hyprctl eval 'hl.dispatch(hl.dsp.workspace.toggle_special("minimized"))' >/dev/null 2>&1
    hyprctl eval 'hl.dispatch(hl.dsp.focus({ workspace = 1 }))' >/dev/null 2>&1
fi
