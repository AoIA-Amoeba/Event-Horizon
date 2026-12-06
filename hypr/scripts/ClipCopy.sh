#!/usr/bin/env bash
# Re-copy a cliphist entry by id, with fallback to preview matching.
# cliphist dedupes on store, so a clicked id may already be dead by the
# time the user clicks it again. Never eval the preview: it is only ever
# passed as an awk variable / plain argument.
set -u

id="${1:-}"
preview="${2:-}"

if [ -z "$id" ]; then
    echo "usage: ClipCopy.sh <id> [preview]" >&2
    exit 2
fi

tmp="$(mktemp "${XDG_RUNTIME_DIR:-/tmp}/clipcopy.XXXXXX")" || exit 3
trap 'rm -f "$tmp"' EXIT

copy_id() {
    cliphist decode "$1" > "$tmp" 2>/dev/null || return 1
    [ -s "$tmp" ] || return 1
    if wl-copy --help 2>&1 | grep -q -- '--type'; then
        wl-copy --type text/plain < "$tmp"
    else
        wl-copy < "$tmp"
    fi
}

# 1. Try the id from the (possibly stale) list entry.
if copy_id "$id"; then
    exit 0
fi

# 2. Fall back to the exact tab-separated preview line.
if [ -n "$preview" ]; then
    fallback_id="$(
        cliphist list 2>/dev/null |
            awk -F'\t' -v p="$preview" '
                {
                    eid = $1
                    sub(/^[^\t]*\t/, "", $0)
                    if ($0 == p) { print eid; exit }
                }'
    )"
    if [ -n "$fallback_id" ] && copy_id "$fallback_id"; then
        exit 0
    fi
fi

echo "ClipCopy: entry not found (id=$id)" >&2
exit 1
