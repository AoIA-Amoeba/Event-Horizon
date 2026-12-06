#!/usr/bin/env bash
# Region screenshot -> OCR -> clipboard. Bound to Super+Shift+O.
set -euo pipefail

command -v grim >/dev/null || { notify-send -u critical "OCR" "grim is not installed"; exit 1; }
command -v slurp >/dev/null || { notify-send -u critical "OCR" "slurp is not installed"; exit 1; }
command -v tesseract >/dev/null || { notify-send -u critical "OCR" "tesseract is not installed"; exit 1; }

region="$(slurp 2>/dev/null)" || exit 0
[ -z "$region" ] && exit 0

tmp="$(mktemp --suffix=.png)"
trap 'rm -f "$tmp"' EXIT

grim -g "$region" "$tmp"

text="$(tesseract "$tmp" stdout 2>/dev/null | sed -e 's/[[:space:]]*$//')"
if [ -z "$text" ]; then
    notify-send -a OCR "OCR" "No text found in selection"
    exit 0
fi

printf '%s' "$text" | wl-copy
notify-send -a OCR "OCR" "Text copied to clipboard"
