#!/usr/bin/env bash
# Battery line for the lock screen. Keeps it short and clean:
#   49%            (discharging)
#   49%  ·  charging
#   100%  ·  full
set -uo pipefail

BAT="/sys/class/power_supply/BAT0"
[ -r "$BAT/capacity" ] || exit 0

cap="$(cat "$BAT/capacity")"
status="$(cat "$BAT/status" 2>/dev/null || true)"

case "$status" in
    Charging) printf '%s%%  ·  charging' "$cap" ;;
    Full)     printf '%s%%  ·  full' "$cap" ;;
    *)        printf '%s%%' "$cap" ;;
esac
