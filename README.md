<div align="center">

# Event Horizon

**A Hyprland desktop on Arch Linux, with a dynamic island that grows into whatever you need.**

<img src="assets/screenshots/at-rest.png" alt="Event Horizon desktop with the island at rest" width="100%">

<br>

<img src="https://img.shields.io/badge/Arch_Linux-1793d1?style=flat-square&logo=archlinux&logoColor=white" alt="Arch Linux">
<img src="https://img.shields.io/badge/Hyprland-00a4c7?style=flat-square&logo=hyprland&logoColor=white" alt="Hyprland">
<img src="https://img.shields.io/badge/Quickshell-5e81ac?style=flat-square" alt="Quickshell">
<img src="https://img.shields.io/badge/Waybar-4c566a?style=flat-square" alt="Waybar">
<img src="https://img.shields.io/badge/License-MIT-2e509e?style=flat-square" alt="MIT License">

[The island](#the-island) · [Gallery](#gallery) · [Install](#install) · [Keybindings](#keybindings) · [What's inside](#whats-inside)

</div>

---

## About

Event Horizon is my Arch Linux rice for Hyprland: a custom Waybar for
workspaces and status, and an expandable **Quickshell island** at the top of
the screen.

The whole desktop is black, white and shades of grey over frosted glass: the
island, Waybar, the taskbar and the settings app all follow the same palette.

The island sits as a small clock pill. Hover and it opens into a launcher,
music player, Wi-Fi manager, system monitor and more. When you are done it
shrinks back to the pill. Notifications show up there too.

A minimal **taskbar** at the bottom lists open windows. It can be hidden from
the island and switched off entirely in settings. A **settings app** built in
Quickshell handles appearance, wallpapers, keybindings, startup apps and the
bar.

## The island

Built with [Quickshell](https://quickshell.org). Hover to expand it, or drive
it from Hyprland keybindings through Quickshell IPC.

| Panel | What it does |
|---|---|
| **Launcher** | Search installed apps and launch them. Recently used apps come first. |
| **Music** | Track title, artist and album art, with previous / play-pause / next. |
| **Wi-Fi** | List networks, rescan, connect, and toggle the radio. |
| **Bluetooth** | Adapter status, connected devices, and a power toggle. |
| **Battery** | Charge level, time remaining, power draw and energy in Wh. |
| **Brightness** | Screen brightness slider, quick levels, and +/− 10% controls. |
| **Volume** | Output volume slider, speaker mute and microphone mute. |
| **Timer** | Set a countdown, then pause, resume, restart or stop it. |
| **System** | Live CPU and memory graphs. |
| **Displays** | Choose the left and right screens and the main display; unplugging the external display returns the island and layout to the laptop screen. |
| **Weather** | Current conditions and a five-day forecast from Open-Meteo. |
| **Record** | One-click screen recording to MP4 in your Videos folder. |

## Taskbar

A small frosted pill at the bottom of the screen, with one icon per open
window. Click to focus, middle-click to close. It stays out of the way of the
island and can be toggled from the button in the island's top-left corner or
switched off for good under **Settings → Bar & island**.

<p align="center">
  <img src="assets/screenshots/taskbar.png" alt="Minimal taskbar with app icons" width="100%">
</p>

## Settings

The settings app is part of the same Quickshell setup. Its pages cover
appearance (gaps, borders, rounding, blur, opacity), wallpapers with live
previews, the bar and taskbar switch, a searchable list of every Hyprland
keybinding, startup apps, system information and the About page.

<table>
  <tr>
    <td width="50%"><img src="assets/screenshots/settings-home.png" alt="Settings home"><br><sub><b>Home</b> · quick access to every page</sub></td>
    <td width="50%"><img src="assets/screenshots/settings-bar.png" alt="Bar and island settings"><br><sub><b>Bar & island</b> · taskbar switch and service restarts</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="assets/screenshots/settings-appearance.png" alt="Appearance settings"><br><sub><b>Appearance</b> · gaps, borders, blur, opacity</sub></td>
    <td width="50%"><img src="assets/screenshots/settings-wallpaper.png" alt="Wallpaper settings"><br><sub><b>Wallpaper</b> · previews and one-click apply</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="assets/screenshots/settings-keyboard.png" alt="Keyboard settings"><br><sub><b>Keyboard</b> · every Hyprland keybinding, searchable</sub></td>
    <td width="50%"><img src="assets/screenshots/settings-system.png" alt="System settings"><br><sub><b>System</b> · device and session details</sub></td>
  </tr>
</table>


## Gallery

<p align="center">
  <img src="assets/screenshots/hyprlock.png" alt="Hyprlock lock screen with a black hole clock wallpaper" width="100%">
  <br><sub><b>Hyprlock</b> · lock screen across both displays</sub>
</p>

<table>
  <tr>
    <td width="50%"><img src="assets/screenshots/music.png" alt="Music panel"><br><sub><b>Music</b> · now playing with controls</sub></td>
    <td width="50%"><img src="assets/screenshots/launcher.png" alt="Launcher panel"><br><sub><b>Launcher</b> · fuzzy app search</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="assets/screenshots/wifi.png" alt="Wi-Fi panel"><br><sub><b>Wi-Fi</b> · networks and signal strength</sub></td>
    <td width="50%"><img src="assets/screenshots/battery.png" alt="Battery panel"><br><sub><b>Battery</b> · charge, time left, power draw</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="assets/screenshots/volume.png" alt="Volume panel"><br><sub><b>Volume</b> · output and mic</sub></td>
    <td width="50%"><img src="assets/screenshots/timer.png" alt="Timer panel"><br><sub><b>Timer</b> · quick countdowns</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="assets/screenshots/system.png" alt="System panel"><br><sub><b>System</b> · CPU and memory history</sub></td>
    <td width="50%"><img src="assets/screenshots/weather.png" alt="Weather panel"><br><sub><b>Weather</b> · five-day forecast</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="assets/screenshots/brightness.png" alt="Brightness panel"><br><sub><b>Brightness</b> · slider, quick levels and steps</sub></td>
    <td width="50%"><img src="assets/screenshots/displays.png" alt="Displays panel"><br><sub><b>Displays</b> · choose the main screen</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="assets/screenshots/record.png" alt="Record panel"><br><sub><b>Record</b> · one-click screen capture</sub></td>
    <td width="50%"><img src="assets/screenshots/notifications.png" alt="Notification in the island"><br><sub><b>Notifications</b> · quiet, in the pill</sub></td>
  </tr>
</table>

## Install

> **Hyprland 0.57 or newer is required.** 0.57 replaced hyprlang with Lua, and
> this repo now ships `hyprland.lua`. The old `.conf` files are gone. If you
> are on an older Hyprland, use an earlier commit or the
> [Lite edition](https://github.com/AoIA-Amoeba/Event-Horizon-Lite).

**Requirements**

- Arch Linux with **Hyprland 0.57+**
- Quickshell, Waybar, Kitty, Rofi, Dunst and Wlogout
- Python 3 for the settings app (Arch ships it)
- `sudo` only if you use the optional dependency step

**Full install**

```bash
git clone https://github.com/AoIA-Amoeba/Event-Horizon.git
cd Event-Horizon
./install.sh          # copy configs, back up anything already there
# or
./install.sh --deps   # also install the Arch packages with pacman
```

`install.sh` copies `hypr/ waybar/ quickshell/ kitty/ rofi/ tofi/ dunst/
wlogout/` into `${XDG_CONFIG_HOME:-~/.config}`, moving existing directories to
`*.bak-<timestamp>` first. Afterwards:

1. Edit `~/.config/hypr/monitors.lua` for your screen layout.
2. Log out and back in — Hyprland reads the Lua config at startup.

**Island only**

The old island installer still works and now understands the Lua config:

```bash
./install-dynamic-island.sh
```

It copies `quickshell/island/shell.qml` and appends an
`hl.on("hyprland.start", ...)` block to `~/.config/hypr/hyprland.lua` unless
the island is already mentioned there.

**Settings app**

The full install includes it. Launch with `SUPER + comma`, or:

```bash
quickshell --no-duplicate --path "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/settings/shell.qml"
```

## Playlist TUI

Browse and play a local music folder in a keyboard-driven terminal interface.
Its monochrome black, white and silver palette follows the Event Horizon
desktop theme.

Requires `mpv` and Python 3 (the curses module is included with Python):

```bash
python3 scripts/playlist_tui.py ~/Music
```

The folder argument is optional and defaults to `~/Music`. Supported formats
are MP3, M4A, FLAC, OGG, OPUS and WAV. Use ↑/↓ or `j`/`k` to select, Enter to
play, Space to pause, `n`/`p` to skip, `r` to toggle repeat for the current
track, `/` to filter by track name, `c` to clear the filter, and `q` to quit.

## Keybindings

Every bind lives in `hypr/hyprland.lua` (core) and `hypr/rice.lua` (extras).
The Settings app reads them directly from those files.

| Keys | Action |
|---|---|
| `SUPER + Q` | Terminal |
| `SUPER + V` / `SUPER + S` | Editor (`code` / `subl`) |
| `SUPER + E` | File manager |
| `SUPER + Y` / `SUPER + N` | Yazi / ncmpcpp |
| `SUPER + ALT + H` / `SUPER + ALT + I` | btop / fastfetch |
| `SUPER + SPACE` | Island launcher |
| `SUPER + A` | Rofi app menu |
| `SUPER + D` | Show desktop / restore |
| `SUPER + C` | Close window |
| `SUPER + W` / `SUPER + F` / `SUPER + P` | Float / fullscreen / pseudo |
| `SUPER + H/J/K/L` | Focus left/down/up/right |
| `SUPER + ALT + L` | Focus right (so `SUPER + L` stays lock) |
| `SUPER + SHIFT + H/J/K/L` | Move window |
| `SUPER + CTRL + H/J/K/L` | Resize window |
| `SUPER + 1..0` | Switch workspace |
| `SUPER + SHIFT + 1..0` | Move window to workspace |
| `SUPER + TAB` / `SUPER + SHIFT + TAB` | Cycle windows |
| `SUPER + L` | **Lock screen** |
| `SUPER + ESCAPE` | Wlogout |
| `SUPER + SHIFT + V` | Clipboard history |
| `SUPER + SHIFT + P` | Colour picker to clipboard |
| `SUPER + SHIFT + O` | OCR region to clipboard |
| `SUPER + PERIOD` | Emoji picker (needs `rofimoji`) |
| `SUPER + grave` | Terminal scratchpad |
| `SUPER + SHIFT + grave` | btop scratchpad |
| `SUPER + ALT + M` | Music scratchpad |
| `SUPER + SHIFT + T` / `SUPER + SHIFT + N` / `SUPER + SHIFT + D` | Island tools / notifications / DND |
| `SUPER + comma` | Settings app |
| `Print` / `SHIFT + Print` | Screenshot to clipboard / annotate |
| `CTRL + Print` / `ALT + Print` | Save screenshot |
| `SUPER + ALT + Print` | Screenshot the island |
| `F1` / `F2` / `F3` | Mute / volume down / volume up |

The island can also be driven from any terminal or script through Quickshell
IPC:

```bash
ISLAND="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/island"
quickshell --path "$ISLAND" ipc call island openLauncher
quickshell --path "$ISLAND" ipc call island openPage Brightness
quickshell --path "$ISLAND" ipc call island toggleNotifications
quickshell --path "$ISLAND" ipc call island toggleMute
quickshell --path "$ISLAND" ipc call island volumeDown
quickshell --path "$ISLAND" ipc call island volumeUp
quickshell --path "$ISLAND" ipc call island brightnessDown
quickshell --path "$ISLAND" ipc call island brightnessUp
quickshell --path "$ISLAND" ipc call island toggleTaskbar
```

`openPage` accepts any panel name (`Launcher`, `Music`, `Wi-Fi`, `Bluetooth`,
`Battery`, `Brightness`, `Volume`, `Timer`, `System`, `Weather`, `Record`,
`Displays`).

## Notes

- **Weather** location is estimated from your IP address.
- The **brightness** panel needs `brightnessctl` and write access to
  `/sys/class/backlight`.
- The **taskbar** lists windows through Quickshell's Hyprland integration; it
  is on by default and can be switched off in settings.
- Wi-Fi, weather, power profiles, notifications, audio and recording each
  need their service or device to be present.
- The AI chat feature has been removed.

## What's inside

| Path | Contents |
|---|---|
| `hypr/hyprland.lua` | Hyprland 0.57 Lua config: monitors, looks, binds, autostart |
| `hypr/rice.lua` | Rice extras: borders, lid lock, OCR, scratchpads, island IPC |
| `hypr/monitors.lua` | Optional per-output layout |
| `hypr/hyprlock.conf` / `hypr/hypridle.conf` | Lock screen and idle behaviour |
| `hypr/scripts/` | Clipboard, scratchpads, battery guard, OCR, wallpaper |
| `quickshell/island/shell.qml` | The island UI and behavior |
| `quickshell/settings/` | The Quickshell settings app and its backend |
| `install.sh` | Full-rice installer (configs + optional pacman deps) |
| `install-dynamic-island.sh` | Island-only installer, Lua-aware |
| `waybar/` | Waybar modules and styling |
| `kitty/` `rofi/` `tofi/` `dunst/` `wlogout/` | Terminal, launcher, notifications, logout menu |
| `cava/` `fastfetch/` `starship/` `ncmpcpp/` `mpd/` | Extra desktop and terminal configs |
| `assets/screenshots/` | Gallery captures |

## Credits

Built on [Hyprland](https://hyprland.org), [Quickshell](https://quickshell.org)
and [Waybar](https://github.com/Alexays/Waybar). Weather data from
[Open-Meteo](https://open-meteo.com).

## License

The project files are licensed under the [MIT License](LICENSE). Artwork and
other third-party media visible in screenshots remain the property of their
respective owners and are not covered by the project license.

<div align="center">
<sub>Made on Arch, by the way.</sub>
</div>
