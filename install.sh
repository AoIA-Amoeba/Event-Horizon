#!/usr/bin/env bash
# Event Horizon installer.
#
# Copies the rice's config directories into $XDG_CONFIG_HOME (default
# ~/.config), backing up anything already there.
#
#   ./install.sh             # copy configs only
#   ./install.sh --deps      # copy configs and install Arch packages
#   ./install.sh --island    # only the Quickshell island + startup entry
#
# Requires Hyprland 0.57 or newer, which reads hyprland.lua.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"

if [[ -z "${HOME:-}" ]]; then
    printf 'HOME is not set. Run this installer as your desktop user.\n' >&2
    exit 1
fi
if [[ "$CONFIG_HOME" != /* ]]; then
    printf 'XDG_CONFIG_HOME must be an absolute path.\n' >&2
    exit 1
fi

MODE="full"
case "${1:-}" in
    --deps)   MODE="deps" ;;
    --island) MODE="island" ;;
    "")       ;;
    *)        printf 'usage: %s [--deps|--island]\n' "$0" >&2; exit 2 ;;
esac

install_dir() {
    local name="$1"
    if [[ -e "$CONFIG_HOME/$name" ]]; then
        mv "$CONFIG_HOME/$name" "$CONFIG_HOME/$name.bak-$STAMP"
        printf 'backed up  %s -> %s.bak-%s\n' "$name" "$name" "$STAMP"
    fi
    cp -a "$REPO_DIR/$name" "$CONFIG_HOME/$name"
    printf 'installed  %s\n' "$name"
}

mkdir -p "$CONFIG_HOME"

if [[ "$MODE" == "island" ]]; then
    install_dir quickshell
else
    for dir in hypr waybar quickshell kitty rofi tofi dunst wlogout; do
        install_dir "$dir"
    done
    chmod +x "$CONFIG_HOME/hypr/scripts/"*.sh 2>/dev/null || true
    chmod +x "$CONFIG_HOME/waybar/scripts/"*.sh 2>/dev/null || true
    chmod +x "$CONFIG_HOME/quickshell/settings/settingsctl.py" 2>/dev/null || true
fi

if [[ "$MODE" == "deps" ]]; then
    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm \
            hyprland hyprlock hypridle waybar quickshell kitty rofi tofi \
            dunst wlogout cliphist wl-clipboard grim slurp satty \
            brightnessctl pamixer playerctl networkmanager upower \
            polkit-kde-agent jq python
    else
        printf 'pacman not found; install the dependencies manually.\n' >&2
    fi
fi

cat <<'EOF'

Done. Log out and back in so Hyprland loads the new config.

  • Screen layout ......... edit ~/.config/hypr/monitors.lua
  • Settings app .......... SUPER + comma
  • Keybind cheatsheet .... see the README

Optional extras (separate packages):
  tesseract   OCR on SUPER + SHIFT + O
  rofimoji    emoji picker on SUPER + .
  grimblast   animated screenshots on SUPER + SHIFT + S
  awww/swww   wallpaper daemon used by WallpaperInit.sh
  hyprpicker  colour picker on SUPER + SHIFT + P

Re-running this script backs up the previous config directories first.
EOF
