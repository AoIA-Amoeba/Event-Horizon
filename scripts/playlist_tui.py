#!/usr/bin/env python3
"""Browse and play a music folder in an Event Horizon-styled terminal UI."""

import argparse
import curses
import shutil
import signal
import subprocess
from pathlib import Path


AUDIO_EXTENSIONS = {".mp3", ".m4a", ".flac", ".ogg", ".opus", ".wav"}
DEFAULT_FOLDER = Path.home() / "Music"
POLL_INTERVAL_MS = 200


def find_tracks(folder):
    try:
        return sorted(
            (
                path
                for path in folder.iterdir()
                if path.is_file() and path.suffix.lower() in AUDIO_EXTENSIONS
            ),
            key=lambda path: path.name.casefold(),
        )
    except FileNotFoundError:
        return []


def next_track_index(current, track_count):
    next_index = current + 1
    return next_index if next_index < track_count else None


def player_command(track):
    return [
        "mpv",
        "--no-terminal",
        "--force-window=no",
        "--no-video",
        "--no-audio-display",
        "--",
        str(track),
    ]


def _add_text(stdscr, row, column, text, width, attributes=0):
    height, screen_width = stdscr.getmaxyx()
    if row < 0 or row >= height or column < 0 or column >= screen_width:
        return
    available = min(width, screen_width - column)
    if available > 0:
        try:
            stdscr.addnstr(row, column, str(text), available, attributes)
        except curses.error:
            pass


def _set_cursor_visibility(visible):
    try:
        curses.curs_set(1 if visible else 0)
    except curses.error:
        pass


def _init_colors():
    if not curses.has_colors():
        return 0, 0, 0
    try:
        curses.start_color()
        curses.use_default_colors()
        curses.init_pair(1, curses.COLOR_WHITE, -1)
        curses.init_pair(2, curses.COLOR_BLACK, curses.COLOR_WHITE)
        return (
            curses.color_pair(1),
            curses.color_pair(2),
            curses.color_pair(1),
        )
    except curses.error:
        return 0, curses.A_REVERSE, 0


def run_tui(stdscr, tracks):
    selected = 0
    current_track = None
    player = None
    paused = False
    repeat_track = False
    exit_handled = False
    filter_text = ""
    filter_input = ""
    filter_active = False
    message = ""

    _set_cursor_visibility(False)
    stdscr.keypad(True)
    stdscr.timeout(POLL_INTERVAL_MS)
    heading_attr, selected_attr, accent_attr = _init_colors()

    def read_key():
        try:
            raw_key = stdscr.get_wch()
        except curses.error:
            return curses.ERR, None
        key = ord(raw_key) if isinstance(raw_key, str) and len(raw_key) == 1 else raw_key
        return key, raw_key

    def visible_tracks():
        query = (filter_input if filter_active else filter_text).casefold()
        return [
            index
            for index, track in enumerate(tracks)
            if query in track.name.casefold()
        ]

    def stop_player():
        nonlocal player, paused
        if player and player.poll() is None:
            if paused:
                try:
                    player.send_signal(signal.SIGCONT)
                except ProcessLookupError:
                    pass
            paused = False
            try:
                player.terminate()
            except ProcessLookupError:
                pass
            try:
                player.wait(timeout=2)
            except subprocess.TimeoutExpired:
                try:
                    player.kill()
                except ProcessLookupError:
                    pass
                player.wait()
        paused = False
        player = None

    def play(index):
        nonlocal player, paused, selected, current_track, exit_handled, message
        stop_player()
        current_track = index
        paused = False
        exit_handled = False
        visible = visible_tracks()
        if index in visible:
            selected = visible.index(index)
        try:
            player = subprocess.Popen(player_command(tracks[index]))
            message = ""
        except OSError as error:
            player = None
            message = f"Could not start mpv: {error}"

    def skip_track(direction):
        nonlocal selected
        visible = visible_tracks()
        if player and player.poll() is None and current_track is not None:
            target = current_track + direction
            if 0 <= target < len(tracks):
                play(target)
        else:
            target = selected + direction
            if visible and 0 <= target < len(visible):
                selected = target
                play(visible[selected])

    try:
        while True:
            if player and not paused and player.poll() is not None and not exit_handled:
                exit_handled = True
                if player.returncode == 0 and current_track is not None:
                    if repeat_track:
                        play(current_track)
                    else:
                        following = next_track_index(current_track, len(tracks))
                        if following is not None:
                            play(following)
                elif player.returncode:
                    message = f"mpv exited with status {player.returncode}"

            visible = visible_tracks()
            selected = min(selected, max(0, len(visible) - 1))
            height, width = stdscr.getmaxyx()
            stdscr.erase()

            _add_text(
                stdscr,
                0,
                0,
                "EVENT HORIZON  /  PLAYLIST TUI",
                width,
                heading_attr | curses.A_BOLD,
            )
            if height < 10 or width < 40:
                _add_text(stdscr, 2, 0, "Resize terminal to at least 40 x 10.", width, curses.A_DIM)
                _add_text(stdscr, height - 1, 0, "q  quit", width, accent_attr)
                stdscr.refresh()
                key, _ = read_key()
                if key in (ord("q"), 27):
                    break
                continue

            _add_text(stdscr, 1, 0, str(tracks[0].parent) if tracks else "No playlist folder", width, curses.A_DIM)
            stdscr.addnstr(2, 0, "─" * (width - 1), width - 1, curses.A_DIM)

            playback_state = "STOPPED"
            if player and player.poll() is None:
                playback_state = "PAUSED" if paused else "PLAYING"
            elif current_track is not None and not message:
                playback_state = "FINISHED"
            now_playing = tracks[current_track].name if current_track is not None else "Nothing playing"
            repeat_label = "  ·  REPEAT TRACK" if repeat_track else ""
            _add_text(
                stdscr,
                3,
                0,
                f"{playback_state}{repeat_label}  ·  {now_playing}",
                width,
                accent_attr | curses.A_BOLD,
            )
            stdscr.addnstr(4, 0, "─" * (width - 1), width - 1, curses.A_DIM)

            count_label = f"{len(visible)} TRACKS"
            active_filter = filter_input if filter_active else filter_text
            if filter_active or filter_text:
                count_label += f"  ·  FILTER: {active_filter}"
            _add_text(stdscr, 5, 0, count_label, width, heading_attr | curses.A_BOLD)

            list_top = 6
            list_rows = max(0, height - list_top - 3)
            if not tracks:
                _add_text(stdscr, list_top, 0, "No supported audio files found in this folder.", width, curses.A_DIM)
            elif not visible:
                _add_text(stdscr, list_top, 0, "No tracks match this filter. Press c to clear it.", width, curses.A_DIM)
            else:
                start = min(max(0, selected - list_rows + 1), max(0, len(visible) - list_rows))
                for row_offset, visible_position in enumerate(
                    range(start, min(start + list_rows, len(visible)))
                ):
                    track_index = visible[visible_position]
                    marker = "▶" if track_index == current_track and player and player.poll() is None else " "
                    label = f"{marker}  {track_index + 1:>3}  {tracks[track_index].name}"
                    attributes = curses.A_NORMAL
                    if visible_position == selected:
                        attributes = selected_attr | curses.A_BOLD
                    elif track_index == current_track:
                        attributes = accent_attr | curses.A_BOLD
                    _add_text(stdscr, list_top + row_offset, 0, label, width, attributes)

            if filter_active:
                controls = f"FILTER > {filter_input}  Enter apply  Esc cancel"
                _set_cursor_visibility(True)
            else:
                controls = "↑/↓ move  Enter play  Space pause  n/p skip  / filter  c clear  r repeat  q quit"
                _set_cursor_visibility(False)
            _add_text(stdscr, height - 2, 0, controls, width, curses.A_DIM)
            _add_text(stdscr, height - 1, 0, message, width, curses.A_BOLD if message else 0)
            if filter_active:
                try:
                    stdscr.move(height - 2, min(len(f"FILTER > {filter_input}"), width - 1))
                except curses.error:
                    pass
            stdscr.refresh()

            key, raw_key = read_key()
            if filter_active:
                if key in (curses.KEY_ENTER, 10, 13):
                    filter_text = filter_input.strip()
                    filter_active = False
                    selected = 0
                    _set_cursor_visibility(False)
                elif key == 27:
                    filter_input = filter_text
                    filter_active = False
                    _set_cursor_visibility(False)
                elif key in (curses.KEY_BACKSPACE, 8, 127):
                    filter_input = filter_input[:-1]
                elif isinstance(raw_key, str) and raw_key.isprintable():
                    filter_input += raw_key
                continue

            if key in (ord("q"), 27):
                break
            if key == ord("/"):
                filter_active = True
                filter_input = filter_text
                _set_cursor_visibility(True)
            elif key == ord("c"):
                filter_text = ""
                selected = 0
                message = ""
            elif key in (curses.KEY_UP, ord("k")) and visible:
                selected = max(0, selected - 1)
            elif key in (curses.KEY_DOWN, ord("j")) and visible:
                selected = min(len(visible) - 1, selected + 1)
            elif key in (curses.KEY_HOME, ord("g")) and visible:
                selected = 0
            elif key in (curses.KEY_END, ord("G")) and visible:
                selected = len(visible) - 1
            elif key in (curses.KEY_ENTER, 10, 13) and visible:
                play(visible[selected])
            elif key == ord(" ") and player and player.poll() is None:
                try:
                    player.send_signal(signal.SIGCONT if paused else signal.SIGSTOP)
                    paused = not paused
                except OSError as error:
                    message = f"Could not toggle playback: {error}"
            elif key == ord("n"):
                skip_track(1)
            elif key == ord("p"):
                skip_track(-1)
            elif key == ord("r"):
                repeat_track = not repeat_track
                message = f"Repeat current track: {'on' if repeat_track else 'off'}"
    finally:
        stop_player()


def main():
    parser = argparse.ArgumentParser(description="Browse and play a music folder with mpv.")
    parser.add_argument("folder", nargs="?", type=Path, default=DEFAULT_FOLDER)
    args = parser.parse_args()
    if not args.folder.is_dir():
        parser.error(f"folder does not exist: {args.folder}")
    if not shutil.which("mpv"):
        parser.error("mpv is required but was not found on PATH")
    curses.wrapper(run_tui, find_tracks(args.folder))


if __name__ == "__main__":
    main()
