#!/usr/bin/env bash
# Low-battery guard. Polls every 60s and acts once when the battery drops
# to the critical threshold while discharging.
#
# Override with env vars:
#   BATTERY_GUARD_THRESHOLD  default 5 (percent)
#   BATTERY_GUARD_ACTION     hibernate|suspend|notify (default hibernate)
set -uo pipefail

THRESHOLD="${BATTERY_GUARD_THRESHOLD:-5}"
ACTION="${BATTERY_GUARD_ACTION:-hibernate}"
BAT="/sys/class/power_supply/BAT0"
STATE="${XDG_CACHE_HOME:-$HOME/.cache}/battery-guard.state"

[ -d "$BAT" ] || exit 0

handled=0
while :; do
    if [ -r "$BAT/capacity" ] && [ -r "$BAT/status" ]; then
        cap="$(cat "$BAT/capacity")"
        status="$(cat "$BAT/status")"
        if [ "$status" = "Discharging" ] && [ "$cap" -le "$THRESHOLD" ]; then
            if [ "$handled" -eq 0 ]; then
                handled=1
                echo "$cap" > "$STATE"
                notify-send -u critical -a "Battery Guard" \
                    "Battery critical (${cap}%)" "Taking action: ${ACTION}"
                case "$ACTION" in
                    hibernate) systemctl hibernate || systemctl suspend || true ;;
                    suspend)   systemctl suspend || true ;;
                    *) : ;;
                esac
            fi
        else
            handled=0
        fi
    fi
    sleep 60
done
