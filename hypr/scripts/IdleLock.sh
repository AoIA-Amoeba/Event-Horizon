#!/usr/bin/env bash
# Media-aware idle lock.
# Skips locking while a media player is actively playing, so watching a
# video or listening to music does not get interrupted. Hypridle's
# ignore_dbus_inhibit already covers apps that hold an idle inhibitor;
# this covers players that do not (e.g. MPD/ncmpcpp).
set -uo pipefail

if command -v playerctl >/dev/null 2>&1; then
    status="$(playerctl status 2>/dev/null || true)"
    if [ "$status" = "Playing" ]; then
        exit 0
    fi
fi

loginctl lock-session
