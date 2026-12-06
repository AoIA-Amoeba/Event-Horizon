#!/usr/bin/env bash
# Open the Event Horizon settings app.
#
# Quickshell keeps running if its only window goes away, and `--no-duplicate`
# then makes every new launch a silent no-op. So: focus the window when it
# exists, and restart the process when it is running without one.
set -u

SETTINGS="$HOME/.config/quickshell/settings/shell.qml"

window_addr() {
    hyprctl clients -j 2>/dev/null | python3 -c '
import json, sys
try:
    clients = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for c in clients:
    if c.get("class") == "org.quickshell" and c.get("title") == "Settings":
        print(c["address"])
        break
'
}

pids() {
    pgrep -f "quickshell.*settings/shell\.qml" || true
}

addr="$(window_addr)"
if [ -n "${addr:-}" ]; then
    hyprctl eval "hl.dispatch(hl.dsp.focus({ window = \"address:$addr\" }))" >/dev/null 2>&1
    exit 0
fi

if [ -n "$(pids)" ]; then
    pkill -f "quickshell.*settings/shell\.qml" >/dev/null 2>&1
    for _ in {1..20}; do
        [ -z "$(pids)" ] && break
        sleep 0.1
    done
fi

setsid -f quickshell --no-duplicate --path "$SETTINGS" >/dev/null 2>&1
