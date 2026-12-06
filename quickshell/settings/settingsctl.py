#!/usr/bin/env python3
"""Backend for Event Horizon Settings.

The QML frontend stays dumb: it asks this script for state and sends changes
back. This script is the only thing that writes config, so every write is
validated, atomic and backed up.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import socket
import subprocess
import sys
import time
from pathlib import Path

HOME = Path.home()
CONFIG = HOME / ".config"
HYPR = CONFIG / "hypr"
STATE_PATH = HYPR / "settings-state.json"
OVERRIDES = HYPR / "settings-overrides.lua"
HYPRLAND_CONF = HYPR / "hyprland.conf"
HYPRLAND_LUA = HYPR / "hyprland.lua"
SETTINGS_DIR = CONFIG / "quickshell" / "settings"
SETTINGS_SHELL = SETTINGS_DIR / "shell.qml"
DOTFILES = HOME / "dotfiles"

DEFAULTS = {
    "gaps_in": 5,
    "gaps_out": 5,
    "border_size": 2,
    "rounding": 10,
    "active_opacity": 1.0,
    "inactive_opacity": 1.0,
    "blur_enabled": True,
    "blur_size": 6,
    "blur_passes": 3,
    "animations": True,
    "taskbar": True,
    "accent": "dedede",
    "inactive_border": "2a2a2a",
}

ACCENTS = [
    "f5f5f5",  # white
    "e2e2e2",  # light grey
    "cfcfcf",  # grey
    "b8b8b8",  # mid grey
    "a0a0a0",  # slate grey
    "888888",  # dark grey
]

SETTING_KEYS = set(DEFAULTS)
INT_RANGES = {
    "gaps_in": (0, 40),
    "gaps_out": (0, 80),
    "border_size": (0, 12),
    "rounding": (0, 40),
    "blur_size": (1, 20),
    "blur_passes": (1, 6),
}
FLOAT_RANGES = {
    "active_opacity": (0.3, 1.0),
    "inactive_opacity": (0.3, 1.0),
}
BOOL_KEYS = {"blur_enabled", "animations", "taskbar"}

IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".gif"}


# --------------------------------------------------------------------------- #
# small helpers
# --------------------------------------------------------------------------- #

def run(args: list[str], timeout: float = 6.0) -> subprocess.CompletedProcess:
    try:
        return subprocess.run(args, capture_output=True, text=True, timeout=timeout)
    except (OSError, subprocess.TimeoutExpired) as error:
        return subprocess.CompletedProcess(args, 1, "", str(error))


def atomic_write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_name(f".{path.name}.tmp")
    temp.write_text(text)
    os.replace(temp, path)


def backup(path: Path) -> Path | None:
    if not path.exists():
        return None
    stamp = time.strftime("%Y%m%d-%H%M%S")
    target = path.with_name(f"{path.name}.bak-settings-{stamp}")
    shutil.copy2(path, target)
    return target


def pgrep(pattern: str) -> bool:
    return run(["pgrep", "-f", pattern]).returncode == 0


def as_bool(value) -> bool:
    if isinstance(value, bool):
        return value
    return str(value).strip().lower() in {"1", "true", "yes", "on"}


def clamp(key: str, value):
    if key in INT_RANGES:
        low, high = INT_RANGES[key]
        return max(low, min(high, int(round(float(value)))))
    if key in FLOAT_RANGES:
        low, high = FLOAT_RANGES[key]
        return round(max(low, min(high, float(value))), 2)
    if key in BOOL_KEYS:
        return as_bool(value)
    if key in ("accent", "inactive_border"):
        text = str(value).strip().lstrip("#").lower()
        if re.fullmatch(r"[0-9a-f]{6}", text):
            return text
        raise ValueError(f"invalid color: {value!r}")
    raise ValueError(f"unknown setting: {key}")


# --------------------------------------------------------------------------- #
# reading current Hyprland state
# --------------------------------------------------------------------------- #

def hypr_option(key: str) -> str | None:
    result = run(["hyprctl", "getoption", key])
    if result.returncode != 0:
        return None
    for line in result.stdout.splitlines():
        if ":" in line:
            return line.split(":", 1)[1].strip()
    return None


def parse_border(raw: str | None) -> str | None:
    if not raw:
        return None
    token = raw.split()[0] if raw.split() else ""
    token = token.lower()
    if token.startswith("0x"):
        token = token[2:]
    if len(token) == 8:
        token = token[2:]  # drop alpha
    return token if re.fullmatch(r"[0-9a-f]{6}", token) else None


def live_values() -> dict:
    values = dict(DEFAULTS)

    ints = {
        "gaps_in": "general:gaps_in",
        "gaps_out": "general:gaps_out",
        "border_size": "general:border_size",
        "rounding": "decoration:rounding",
        "blur_size": "decoration:blur:size",
        "blur_passes": "decoration:blur:passes",
    }
    for key, option in ints.items():
        raw = hypr_option(option)
        if raw:
            candidates = re.findall(r"-?\d+", raw)
            if candidates:
                values[key] = int(candidates[0])

    floats = {
        "active_opacity": "decoration:active_opacity",
        "inactive_opacity": "decoration:inactive_opacity",
    }
    for key, option in floats.items():
        raw = hypr_option(option)
        if raw:
            match = re.search(r"-?\d+(?:\.\d+)?", raw)
            if match:
                values[key] = round(float(match.group(0)), 2)

    for key, option in (("blur_enabled", "decoration:blur:enabled"),
                        ("animations", "animations:enabled")):
        raw = hypr_option(option)
        if raw:
            match = re.search(r"-?\d+", raw)
            if match:
                values[key] = int(match.group(0)) != 0

    accent = parse_border(hypr_option("general:col.active_border"))
    if accent:
        values["accent"] = accent

    inactive = parse_border(hypr_option("general:col.inactive_border"))
    if inactive:
        values["inactive_border"] = inactive

    saved = read_state()
    values["taskbar"] = bool(saved.get("taskbar", DEFAULTS["taskbar"]))

    return values


def current_wallpaper(state: dict) -> str:
    result = run(["awww", "query"])
    if result.returncode == 0:
        for line in result.stdout.splitlines():
            marker = "currently displaying: image:"
            if marker in line:
                return line.split(marker, 1)[1].strip()
    return str(state.get("wallpaper", ""))


def read_state() -> dict:
    try:
        data = json.loads(STATE_PATH.read_text())
        if isinstance(data, dict):
            return data
    except (OSError, json.JSONDecodeError):
        pass
    return {}


def write_state(state: dict) -> None:
    atomic_write(STATE_PATH, json.dumps(state, indent=2) + "\n")


# --------------------------------------------------------------------------- #
# generating the managed Hyprland include
# --------------------------------------------------------------------------- #

def ensure_sourced() -> None:
    """Make sure hyprland.lua loads the generated Lua overrides last."""
    try:
        text = HYPRLAND_LUA.read_text()
    except OSError:
        return
    if "settings-overrides.lua" in text:
        return
    backup(HYPRLAND_LUA)
    block = (
        "\n-- --- Event Horizon Settings -------------------------------------------\n"
        "-- Live customization from the Settings app. Loaded last so its values\n"
        "-- win over the rest of the config. Remove this block to stop the\n"
        "-- Settings app from changing your desktop.\n"
        'pcall(dofile, os.getenv("HOME") .. "/.config/hypr/settings-overrides.lua")\n'
        "-- ----------------------------------------------------------------------\n"
    )
    atomic_write(HYPRLAND_LUA, text.rstrip("\n") + "\n" + block)


def keybind_present() -> bool:
    try:
        text = HYPRLAND_LUA.read_text()
    except OSError:
        return False
    return "quickshell/settings/shell.qml" in text


def render_overrides(state: dict) -> str:
    gaps_in = state["gaps_in"]
    gaps_out = state["gaps_out"]
    border = state["border_size"]
    rounding = state["rounding"]
    active_opacity = state["active_opacity"]
    inactive_opacity = state["inactive_opacity"]
    blur_size = state["blur_size"]
    blur_passes = state["blur_passes"]
    blur = "true" if state["blur_enabled"] else "false"
    animations = "true" if state["animations"] else "false"
    accent = state["accent"]
    inactive = state["inactive_border"]

    return f"""-- Generated by Event Horizon Settings.
-- Every value below is owned by the Settings app and will be rewritten.
-- Edit them in Settings, or remove the dofile() line in hyprland.lua.

hl.config({{
    general = {{
        gaps_in     = {gaps_in},
        gaps_out    = {gaps_out},
        border_size = {border},

        col = {{
            active_border   = {{ colors = {{ "rgba({accent}ff)", "rgba({accent}99)" }}, angle = 45 }},
            inactive_border = {{ colors = {{ "rgba({inactive}ff)", "rgba({inactive}77)" }}, angle = 45 }},
        }},
    }},

    decoration = {{
        rounding         = {rounding},
        active_opacity   = {active_opacity:.2f},
        inactive_opacity = {inactive_opacity:.2f},

        blur = {{
            enabled = {blur},
            size    = {blur_size},
            passes  = {blur_passes},
        }},
    }},

    animations = {{
        enabled = {animations},
    }},
}})
"""


def save_overrides(state: dict) -> None:
    ensure_sourced()
    atomic_write(OVERRIDES, render_overrides(state))


def seeded_state() -> dict:
    state = read_state()
    live = live_values()
    for key in SETTING_KEYS:
        if key not in state:
            state[key] = live[key]
        try:
            state[key] = clamp(key, state[key])
        except (ValueError, TypeError):
            state[key] = live[key]
    if not state.get("wallpaper"):
        state["wallpaper"] = current_wallpaper(state) or ""
    return state


# --------------------------------------------------------------------------- #
# applying values live
# --------------------------------------------------------------------------- #

def _lua_bool(value) -> str:
    return "true" if value else "false"


def apply_live(key: str, value, state: dict | None = None) -> None:
    """Apply one setting at runtime through Hyprland's Lua IPC.

    `hyprctl keyword` is a no-op in Lua mode, so every change goes through
    hyprctl eval with the matching hl.config() call.
    """
    state = state or {}
    if key == "gaps_in":
        lua = f"hl.config({{ general = {{ gaps_in = {int(value)} }} }})"
    elif key == "gaps_out":
        lua = f"hl.config({{ general = {{ gaps_out = {int(value)} }} }})"
    elif key == "border_size":
        lua = f"hl.config({{ general = {{ border_size = {int(value)} }} }})"
    elif key == "rounding":
        lua = f"hl.config({{ decoration = {{ rounding = {int(value)} }} }})"
    elif key == "active_opacity":
        lua = f"hl.config({{ decoration = {{ active_opacity = {float(value):.2f} }} }})"
    elif key == "inactive_opacity":
        lua = f"hl.config({{ decoration = {{ inactive_opacity = {float(value):.2f} }} }})"
    elif key == "blur_enabled":
        lua = f"hl.config({{ decoration = {{ blur = {{ enabled = {_lua_bool(value)} }} }} }})"
    elif key == "blur_size":
        lua = f"hl.config({{ decoration = {{ blur = {{ size = {int(value)} }} }} }})"
    elif key == "blur_passes":
        lua = f"hl.config({{ decoration = {{ blur = {{ passes = {int(value)} }} }} }})"
    elif key == "animations":
        lua = f"hl.config({{ animations = {{ enabled = {_lua_bool(value)} }} }})"
    elif key in {"accent", "inactive_border"}:
        active = state.get("accent", "dedede")
        inactive = state.get("inactive_border", "2a2a2a")
        lua = (
            "hl.config({ general = { col = { "
            f'active_border = {{ colors = {{ "rgba({active}ff)", "rgba({active}99)" }}, angle = 45 }}, '
            f'inactive_border = {{ colors = {{ "rgba({inactive}ff)", "rgba({inactive}77)" }}, angle = 45 }}, '
            "} } })"
        )
    else:
        return
    run(["hyprctl", "eval", lua])


# --------------------------------------------------------------------------- #
# wallpapers
# --------------------------------------------------------------------------- #

def wallpaper_dirs() -> list[Path]:
    return [
        HOME / "Pictures" / "wallpapers",
        HOME / "Downloads",
        CONFIG / "assets" / "backgrounds",
    ]


def list_wallpapers() -> list[dict]:
    state = read_state()
    current = current_wallpaper(state)
    seen: set[str] = set()
    items: list[dict] = []

    for directory in wallpaper_dirs():
        if not directory.is_dir():
            continue
        try:
            entries = sorted(directory.iterdir(), key=lambda p: p.name.lower())
        except OSError:
            continue
        for entry in entries:
            if not entry.is_file() or entry.suffix.lower() not in IMAGE_EXTENSIONS:
                continue
            if entry.parent.name == "Screenshots":
                continue
            path = str(entry)
            if path in seen:
                continue
            seen.add(path)
            items.append({
                "path": path,
                "name": entry.stem.replace("_", " ").replace("-", " "),
                "folder": directory.name,
                "current": path == current,
            })

    items.sort(key=lambda item: (not item["current"], item["folder"], item["name"].lower()))
    return items[:80]


def set_wallpaper(path: str) -> None:
    image = Path(path).expanduser().resolve()
    if not image.is_file() or image.suffix.lower() not in IMAGE_EXTENSIONS:
        raise ValueError(f"not an image: {path}")
    state = seeded_state()
    state["wallpaper"] = str(image)
    write_state(state)
    save_overrides(state)
    apply_wallpaper(str(image))


def apply_wallpaper(path: str) -> None:
    run(["awww", "img", path, "--resize", "crop", "--transition-type", "outer",
         "--transition-fps", "60", "--transition-duration", "0.8"], timeout=20)


# --------------------------------------------------------------------------- #
# keybinds
# --------------------------------------------------------------------------- #

def expand_vars(text: str, variables: dict[str, str], depth: int = 0) -> str:
    if depth > 8:
        return text

    def replace(match: re.Match) -> str:
        name = match.group(1)
        return variables.get(name, match.group(0))

    expanded = re.sub(r"\$([A-Za-z_][A-Za-z0-9_]*)", replace, text)
    return expand_vars(expanded, variables, depth + 1) if expanded != text else expanded


def parse_keybinds() -> list[dict]:
    files = [HYPRLAND_CONF, OVERRIDES]
    variables: dict[str, str] = {}
    raw_lines: list[tuple[str, int]] = []
    for file in files:
        try:
            lines = file.read_text().splitlines()
        except OSError:
            continue
        for number, line in enumerate(lines, 1):
            stripped = line.strip()
            if not stripped or stripped.startswith("#"):
                continue
            var = re.match(r"^\$([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.+?)\s*$", stripped)
            if var:
                variables[var.group(1)] = var.group(2)
                continue
            if re.match(r"^bind[eml]?\s*=", stripped):
                raw_lines.append((stripped, number))

    binds: list[dict] = []
    for line, number in raw_lines:
        match = re.match(r"^bind([eml]?)\s*=\s*(.*)$", line)
        if not match:
            continue
        parts = [part.strip() for part in match.group(2).split(",", 3)]
        if len(parts) < 3:
            continue
        mods_raw, key_raw, dispatcher, *rest = parts + [""] * (4 - len(parts))
        mods = [m for m in re.split(r"[\s+]+", expand_vars(mods_raw, variables)) if m]
        key = expand_vars(key_raw, variables)
        dispatcher = expand_vars(dispatcher, variables)
        argument = expand_vars(rest[0] if rest else "", variables)

        if not dispatcher:
            continue
        if dispatcher in {"exec", "execr"}:
            category = "Apps & utilities"
        elif dispatcher.startswith(("workspace", "movetoworkspace", "movetoworkspacesilent")):
            category = "Workspaces"
        elif dispatcher in {"movefocus", "movewindow", "resizeactive", "swapwindow", "cyclenext"}:
            category = "Windows"
        elif dispatcher in {"fullscreen", "togglefloating", "pseudo", "pin", "killactive"}:
            category = "Windows"
        elif dispatcher in {"togglespecialworkspace", "focusmonitor", "movecurrentworkspacetomonitor"}:
            category = "Displays"
        else:
            category = "Other"

        binds.append({
            "id": f"{number}-{key}-{dispatcher}",
            "mods": [mod.upper() for mod in mods],
            "key": key,
            "dispatcher": dispatcher,
            "argument": argument,
            "category": category,
            "line": number,
        })
    return binds


# --------------------------------------------------------------------------- #
# Lua keybinds (Hyprland 0.57+)
# --------------------------------------------------------------------------- #

DIRECTION_SHORT = {"left": "l", "right": "r", "up": "u", "down": "d"}


def _split_lua_top_level(text: str, separator: str) -> list[str]:
    """Split on a separator while ignoring quoted strings and nested brackets."""
    parts: list[str] = []
    buffer: list[str] = []
    depth = 0
    quote = ""
    index = 0
    while index < len(text):
        char = text[index]
        if quote:
            buffer.append(char)
            if char == "\\" and index + 1 < len(text):
                buffer.append(text[index + 1])
                index += 2
                continue
            if char == quote:
                quote = ""
            index += 1
            continue
        if char in "'\"":
            quote = char
            buffer.append(char)
        elif char in "([{":
            depth += 1
            buffer.append(char)
        elif char in ")]}":
            depth -= 1
            buffer.append(char)
        elif depth == 0 and text.startswith(separator, index):
            parts.append("".join(buffer))
            buffer = []
            index += len(separator)
            continue
        else:
            buffer.append(char)
        index += 1
    parts.append("".join(buffer))
    return [part.strip() for part in parts]


def _lua_string(expr: str) -> str:
    body = expr[1:-1]
    return re.sub(
        r"\\(.)",
        lambda match: {"n": "\n", "t": "\t", "r": "\r"}.get(match.group(1), match.group(1)),
        body,
    )


def _lua_value(expr: str, env: dict):
    """Evaluate the simple string/number expressions used in bind lines."""
    expr = expr.strip()
    if not expr:
        return None
    pieces = _split_lua_top_level(expr, "..")
    if len(pieces) > 1:
        values = [_lua_value(piece, env) for piece in pieces]
        if any(value is None for value in values):
            return None
        return "".join(str(value) for value in values)
    if re.fullmatch(r"os\.getenv\((['\"])HOME\1\)", expr):
        return "$HOME"
    if len(expr) >= 2 and expr[0] in "'\"" and expr[-1] == expr[0]:
        return _lua_string(expr)
    if re.fullmatch(r"-?\d+", expr):
        return int(expr)
    modulo = re.fullmatch(r"([A-Za-z_]\w*)\s*%\s*(\d+)", expr)
    if modulo and modulo.group(1) in env:
        return int(env[modulo.group(1)]) % int(modulo.group(2))
    if expr in env:
        return env[expr]
    return {"true": True, "false": False}.get(expr)


def _lua_table(expr: str, env: dict) -> dict:
    match = re.search(r"\{(.*)\}", expr, re.S)
    if not match:
        return {}
    table = {}
    for pair in _split_lua_top_level(match.group(1), ","):
        if "=" not in pair:
            continue
        key, value = pair.split("=", 1)
        table[key.strip()] = _lua_value(value, env)
    return table


def _parse_lua_dispatch(expr: str, env: dict) -> tuple[str, str]:
    expr = expr.strip()
    nested = re.match(r"hl\.dsp\.([A-Za-z_]\w*)\.([A-Za-z_]\w*)\((.*)\)$", expr, re.S)
    if nested:
        _group, name, args = nested.groups()
        table = _lua_table(args, env)
        if name == "close":
            return "killactive", ""
        if name == "float":
            return "togglefloating", ""
        if name == "fullscreen":
            return "fullscreen", ""
        if name == "pseudo":
            return "pseudo", ""
        if name == "drag":
            return "drag", ""
        if name == "toggle_special":
            value = _lua_value(args, env)
            return "togglespecialworkspace", "" if value is None else str(value)
        if name == "cycle_next":
            return "cyclenext", "prev" if table.get("next") is False else ""
        if name in {"move", "focus"}:
            if "direction" in table:
                dispatcher = "movewindow" if name == "move" else "movefocus"
                direction = str(table["direction"])
                return dispatcher, DIRECTION_SHORT.get(direction, direction)
            if "workspace" in table:
                dispatcher = "movetoworkspace" if name == "move" else "workspace"
                return dispatcher, str(table["workspace"])
        if name == "resize":
            return "resizeactive", f"{table.get('x', 0)} {table.get('y', 0)}"
        return name, ""

    simple = re.match(r"hl\.dsp\.([A-Za-z_]\w*)\((.*)\)$", expr, re.S)
    if simple:
        name, args = simple.groups()
        table = _lua_table(args, env)
        if name == "exec_cmd":
            value = _lua_value(args, env)
            return "exec", "" if value is None else str(value)
        if name == "focus":
            if "direction" in table:
                direction = str(table["direction"])
                return "movefocus", DIRECTION_SHORT.get(direction, direction)
            if "workspace" in table:
                return "workspace", str(table["workspace"])
        value = _lua_value(args, env)
        return name, "" if value is None else str(value)

    return "unknown", ""


def _bind_category(dispatcher: str) -> str:
    if dispatcher in {"exec", "execr"}:
        return "Apps & utilities"
    if dispatcher.startswith(("workspace", "movetoworkspace", "movetoworkspacesilent")):
        return "Workspaces"
    if dispatcher in {"movefocus", "movewindow", "resizeactive", "swapwindow", "cyclenext", "drag"}:
        return "Windows"
    if dispatcher in {"fullscreen", "togglefloating", "pseudo", "pin", "killactive"}:
        return "Windows"
    if dispatcher in {"togglespecialworkspace", "focusmonitor", "movecurrentworkspacetomonitor"}:
        return "Displays"
    return "Other"


def _bind_call_arguments(line: str) -> str | None:
    start = line.find("hl.bind(")
    if start < 0:
        return None
    depth = 0
    quote = ""
    index = start + len("hl.bind")
    while index < len(line):
        char = line[index]
        if quote:
            if char == "\\":
                index += 2
                continue
            if char == quote:
                quote = ""
        elif char in "'\"":
            quote = char
        elif char == "(":
            depth += 1
        elif char == ")":
            depth -= 1
            if depth == 0:
                return line[start + len("hl.bind("):index]
        index += 1
    return None


def _append_lua_bind(binds: list[dict], combo_expr: str, action_expr: str,
                     env: dict, line_number: int) -> None:
    combo = _lua_value(combo_expr, env)
    if combo is None:
        return
    parts = [part.strip() for part in str(combo).split("+") if part.strip()]
    if not parts:
        return
    key = parts[-1]
    dispatcher, argument = _parse_lua_dispatch(action_expr, env)
    if dispatcher == "unknown":
        return
    binds.append({
        "id": f"{line_number}-{len(binds)}-{key}-{dispatcher}",
        "mods": [mod.upper() for mod in parts[:-1]],
        "key": key,
        "dispatcher": dispatcher,
        "argument": argument,
        "category": _bind_category(dispatcher),
        "line": line_number,
    })


def parse_lua_keybinds() -> list[dict]:
    """Read the actual hl.bind() calls from the Lua config, loop binds included."""
    try:
        lines = HYPRLAND_LUA.read_text().splitlines()
    except OSError:
        return []

    variables: dict[str, object] = {}
    binds: list[dict] = []
    loop: dict | None = None

    for number, raw_line in enumerate(lines, 1):
        line = raw_line.strip()
        if not line or line.startswith("--"):
            continue

        if loop is not None:
            if re.match(r"end\b", line):
                for value in range(loop["start"], loop["end"] + 1):
                    env = dict(variables)
                    env[loop["var"]] = value
                    for name, expression in loop["locals"]:
                        evaluated = _lua_value(expression, env)
                        if evaluated is not None:
                            env[name] = evaluated
                    for combo_expr, action_expr, bind_line in loop["binds"]:
                        _append_lua_bind(binds, combo_expr, action_expr, env, bind_line)
                loop = None
                continue
            local = re.match(r"local\s+([A-Za-z_]\w*)\s*=\s*(.+)$", line)
            if local:
                loop["locals"].append((local.group(1), local.group(2)))
                continue
            arguments = _bind_call_arguments(line)
            if arguments is not None:
                parts = _split_lua_top_level(arguments, ",")
                if len(parts) >= 2:
                    loop["binds"].append((parts[0], parts[1], number))
            continue

        local = re.match(r"local\s+([A-Za-z_]\w*)\s*=\s*(.+)$", line)
        if local:
            evaluated = _lua_value(local.group(2), variables)
            if evaluated is not None:
                variables[local.group(1)] = evaluated
            continue

        for_loop = re.match(r"for\s+([A-Za-z_]\w*)\s*=\s*(-?\d+)\s*,\s*(-?\d+)\s+do\b", line)
        if for_loop:
            loop = {
                "var": for_loop.group(1),
                "start": int(for_loop.group(2)),
                "end": int(for_loop.group(3)),
                "locals": [],
                "binds": [],
            }
            continue

        arguments = _bind_call_arguments(line)
        if arguments is None:
            continue
        parts = _split_lua_top_level(arguments, ",")
        if len(parts) >= 2:
            _append_lua_bind(binds, parts[0], parts[1], variables, number)

    return binds


# --------------------------------------------------------------------------- #
# startup apps
# --------------------------------------------------------------------------- #

OFF_MARKER = "-- [settings:off] "


def parse_startup() -> list[dict]:
    """Read hl.exec_cmd() entries from the Lua autostart block."""
    try:
        lines = HYPRLAND_LUA.read_text().splitlines()
    except OSError:
        return []
    items = []
    in_start = False
    for number, line in enumerate(lines, 1):
        disabled = False
        candidate = line.strip()
        if candidate.startswith(OFF_MARKER):
            disabled = True
            candidate = candidate[len(OFF_MARKER):].strip()
        if 'hl.on("hyprland.start"' in candidate:
            in_start = True
            continue
        if in_start and candidate == "end)":
            break
        if not in_start:
            continue
        match = re.match(r"^hl\.exec_cmd\((.*)\)$", candidate)
        if not match:
            continue
        evaluated = _lua_value(match.group(1), {"home": "$HOME"})
        command = str(evaluated) if evaluated is not None else match.group(1).strip()
        items.append({
            "id": str(number),
            "command": command,
            "disabled": disabled,
            "name": describe_command(command),
        })
    return items


def describe_command(command: str) -> str:
    cleaned = command.strip()
    cleaned = re.sub(r"^sh\s+-c\s+['\"]?", "", cleaned)
    parts = cleaned.split()
    if not parts:
        return "Startup command"
    name = Path(parts[0]).name
    if name in {"sh", "bash"} and len(parts) > 1:
        name = Path(parts[1]).name
    return name


def toggle_startup(item_id: str) -> None:
    try:
        lines = HYPRLAND_LUA.read_text().splitlines()
    except OSError as error:
        raise ValueError(str(error)) from error
    try:
        index = int(item_id) - 1
    except ValueError as error:
        raise ValueError("bad startup id") from error
    if index < 0 or index >= len(lines):
        raise ValueError("startup entry not found")

    line = lines[index]
    stripped = line.strip()
    indent = line[:len(line) - len(stripped)]
    if stripped.startswith(OFF_MARKER):
        lines[index] = indent + stripped[len(OFF_MARKER):]
    elif stripped.startswith("hl.exec_cmd("):
        lines[index] = indent + OFF_MARKER + stripped
    else:
        raise ValueError("startup entry changed; refresh the list")

    backup(HYPRLAND_LUA)
    atomic_write(HYPRLAND_LUA, "\n".join(lines) + "\n")


# --------------------------------------------------------------------------- #
# system info and actions
# --------------------------------------------------------------------------- #

def read_uptime() -> str:
    try:
        seconds = int(float(Path("/proc/uptime").read_text().split()[0]))
    except (OSError, ValueError):
        return "unknown"
    days, seconds = divmod(seconds, 86400)
    hours, seconds = divmod(seconds, 3600)
    minutes = seconds // 60
    if days:
        return f"{days}d {hours}h {minutes}m"
    if hours:
        return f"{hours}h {minutes}m"
    return f"{minutes}m"


def cpu_model() -> str:
    try:
        for line in Path("/proc/cpuinfo").read_text().splitlines():
            if line.lower().startswith("model name"):
                return line.split(":", 1)[1].strip()
    except OSError:
        pass
    return "unknown"


def memory_total() -> str:
    try:
        for line in Path("/proc/meminfo").read_text().splitlines():
            if line.startswith("MemTotal:"):
                kib = int(line.split()[1])
                return f"{kib / 1024 / 1024:.1f} GB"
    except (OSError, ValueError):
        pass
    return "unknown"


def monitor_summary() -> tuple[str, str, int]:
    result = run(["hyprctl", "monitors", "-j"])
    if result.returncode != 0:
        return ("unknown", "unknown", 0)
    try:
        monitors = json.loads(result.stdout)
    except json.JSONDecodeError:
        return ("unknown", "unknown", 0)
    if not monitors:
        return ("unknown", "unknown", 0)
    main = next((m for m in monitors if m.get("focused")), monitors[0])
    resolution = f'{main.get("width", "?")} × {main.get("height", "?")}'
    refresh = f'{round(float(main.get("refreshRate", 0)))} Hz'
    return (resolution, refresh, len(monitors))


def system_info() -> dict:
    resolution, refresh, monitor_count = monitor_summary()
    hypr = run(["hyprctl", "version"]).stdout.splitlines()
    qs = run(["qs", "--version"]).stdout.strip()
    return {
        "hostname": socket.gethostname(),
        "user": os.environ.get("USER") or "user",
        "kernel": os.uname().release,
        "os": "Arch Linux",
        "hyprland": hypr[0] if hypr else "unknown",
        "quickshell": qs or "unknown",
        "uptime": read_uptime(),
        "cpu": cpu_model(),
        "memory": memory_total(),
        "resolution": resolution,
        "refresh": refresh,
        "monitors": monitor_count,
        "shell": os.environ.get("SHELL", "unknown"),
        "bar_running": pgrep(r"(^|/)waybar( |$)"),
        "island_running": pgrep(r"quickshell.*island/shell\.qml"),
        "wallpaper": current_wallpaper(read_state()),
    }


def launch(args: list[str]) -> None:
    subprocess.Popen(
        args,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )


def restart(target: str) -> None:
    if target == "bar":
        run(["pkill", "-x", "waybar"])
        launch(["waybar",
                "-c", str(CONFIG / "waybar" / "config.jsonc"),
                "-s", str(CONFIG / "waybar" / "style.css")])
    elif target == "island":
        run(["pkill", "-f", "quickshell.*island/shell.qml"])
        time.sleep(0.15)
        launch(["quickshell", "--no-duplicate", "--path",
                str(CONFIG / "quickshell" / "island" / "shell.qml")])
    elif target == "hypr":
        run(["hyprctl", "reload"])
    else:
        raise ValueError(f"unknown action: {target}")


def open_target(target: str) -> None:
    paths = {
        "config": HYPR,
        "wallpapers": HOME / "Pictures" / "wallpapers",
        "quickshell": CONFIG / "quickshell",
        "readme": DOTFILES / "README.md",
        "settings": SETTINGS_DIR,
        "bar": CONFIG / "waybar",
        "island": CONFIG / "quickshell" / "island",
    }
    urls = {
        "github": "https://github.com/AoIA-Amoeba/Event-Horizon",
        "hyprland-docs": "https://wiki.hyprland.org",
        "quickshell-docs": "https://quickshell.org",
    }
    if target in urls:
        launch(["xdg-open", urls[target]])
        return
    path = paths.get(target)
    if not path or not path.exists():
        raise ValueError(f"nothing to open for {target}")
    launch(["xdg-open", str(path)])


# --------------------------------------------------------------------------- #
# commands
# --------------------------------------------------------------------------- #

def command_get() -> None:
    state = seeded_state()
    values = live_values()
    for key in SETTING_KEYS:
        state[key] = values[key]
    print(json.dumps({
        "values": values,
        "state": state,
        "wallpaper": current_wallpaper(state),
        "accents": ACCENTS,
        "defaults": DEFAULTS,
        "settingsShell": str(SETTINGS_SHELL),
        "overrides": str(OVERRIDES),
        "hyprlandLua": str(HYPRLAND_LUA),
        "hyprlandConf": str(HYPRLAND_CONF),
    }))


def command_init() -> None:
    ensure_sourced()
    state = seeded_state()
    save_overrides(state)
    state["wallpaper"] = current_wallpaper(state)
    write_state(state)
    command_get()


def command_set(args: list[str]) -> None:
    if len(args) < 2:
        raise ValueError("usage: set <key> <value>")
    key, raw = args[0], args[1]
    state = seeded_state()
    value = clamp(key, raw)
    state[key] = value
    if key == "accent":
        state["accent"] = value
    write_state(state)
    save_overrides(state)
    apply_live(key, value, state)
    print(json.dumps({"ok": True, "key": key, "value": value}))


def command_preview(args: list[str]) -> None:
    if len(args) < 2:
        raise ValueError("usage: preview <key> <value>")
    key, raw = args[0], args[1]
    value = clamp(key, raw)
    state = seeded_state()
    state[key] = value
    apply_live(key, value, state)
    print(json.dumps({"ok": True, "key": key, "value": value}))


def command_reset() -> None:
    state = seeded_state()
    for key, value in DEFAULTS.items():
        state[key] = value
    write_state(state)
    save_overrides(state)
    for key, value in DEFAULTS.items():
        apply_live(key, value, state)
    print(json.dumps({"ok": True, "values": DEFAULTS}))


def command_system() -> None:
    print(json.dumps(system_info()))


def command_keybinds() -> None:
    binds = parse_lua_keybinds()
    if not binds:
        binds = parse_keybinds()
    print(json.dumps(binds))


def command_startup() -> None:
    print(json.dumps(parse_startup()))


def command_wallpapers() -> None:
    print(json.dumps(list_wallpapers()))


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    command = sys.argv[1]
    args = sys.argv[2:]
    try:
        if command == "get":
            command_get()
        elif command == "init":
            command_init()
        elif command == "set":
            command_set(args)
        elif command == "preview":
            command_preview(args)
        elif command == "reset":
            command_reset()
        elif command == "system":
            command_system()
        elif command == "keybinds":
            command_keybinds()
        elif command == "startup":
            command_startup()
        elif command == "wallpapers":
            command_wallpapers()
        elif command == "set-wallpaper":
            set_wallpaper(args[0])
            print(json.dumps({"ok": True, "wallpaper": str(Path(args[0]).expanduser().resolve())}))
        elif command == "toggle-startup":
            toggle_startup(args[0])
            print(json.dumps({"ok": True, "items": parse_startup()}))
        elif command == "restart":
            restart(args[0])
            print(json.dumps({"ok": True}))
        elif command == "open":
            open_target(args[0])
            print(json.dumps({"ok": True}))
        else:
            print(f"unknown command: {command}", file=sys.stderr)
            return 2
    except (ValueError, IndexError) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
