import curses
import signal
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts.playlist_tui import find_tracks, next_track_index, player_command, run_tui


class FakeScreen:
    def __init__(self, keys, on_key=None):
        self.keys = iter(keys)
        self.on_key = on_key
        self.lines = []

    def getmaxyx(self):
        return 24, 80

    def keypad(self, _enabled):
        pass

    def timeout(self, _milliseconds):
        pass

    def erase(self):
        pass

    def addnstr(self, _row, _column, text, _width, _attributes=0):
        self.lines.append(text)

    def move(self, _row, _column):
        pass

    def refresh(self):
        pass

    def get_wch(self):
        key = next(self.keys)
        if self.on_key:
            self.on_key(key)
        return key


class FakePlayer:
    def __init__(self):
        self.events = []
        self.running = True
        self.returncode = None

    def poll(self):
        return None if self.running else self.returncode

    def send_signal(self, value):
        self.events.append(("signal", value))

    def terminate(self):
        self.events.append(("terminate",))
        self.running = False
        self.returncode = -signal.SIGTERM

    def wait(self, timeout=None):
        return self.returncode

    def complete(self):
        self.running = False
        self.returncode = 0


class PlaylistTuiTests(unittest.TestCase):
    def test_find_tracks_filters_and_sorts_supported_files(self):
        with tempfile.TemporaryDirectory() as temporary_directory:
            folder = Path(temporary_directory)
            (folder / "zeta.FLAC").touch()
            (folder / "Alpha.mp3").touch()
            (folder / "notes.txt").touch()
            (folder / "nested").mkdir()

            self.assertEqual(
                [track.name for track in find_tracks(folder)],
                ["Alpha.mp3", "zeta.FLAC"],
            )

    def test_find_tracks_returns_empty_for_missing_folder(self):
        self.assertEqual(find_tracks(Path("/path/that/does/not/exist")), [])

    def test_next_track_index_stops_at_playlist_end(self):
        self.assertEqual(next_track_index(0, 3), 1)
        self.assertIsNone(next_track_index(2, 3))

    def test_player_command_passes_track_paths_as_one_argument(self):
        track = Path("/music/Live set/01 - Intro.mp3")
        command = player_command(track)

        self.assertEqual(command[-2:], ["--", str(track)])

    def test_tui_renders_empty_state_and_quits(self):
        screen = FakeScreen([ord("q")])
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ):
            run_tui(screen, [])

        self.assertIn("No supported audio files found in this folder.", screen.lines)

    def test_quitting_while_paused_resumes_player_before_terminating(self):
        screen = FakeScreen([10, ord(" "), ord("q")])
        player = FakePlayer()
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ), patch("scripts.playlist_tui.subprocess.Popen", return_value=player):
            run_tui(screen, [Path("track.mp3")])

        self.assertEqual(
            player.events,
            [
                ("signal", signal.SIGSTOP),
                ("signal", signal.SIGCONT),
                ("terminate",),
            ],
        )

    def test_next_skip_uses_playing_track_not_selection(self):
        players = [FakePlayer(), FakePlayer()]
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ), patch("scripts.playlist_tui.subprocess.Popen", side_effect=players) as popen:
            run_tui(
                FakeScreen([10, ord("G"), ord("n"), ord("q")]),
                [Path("A.mp3"), Path("B.mp3"), Path("C.mp3")],
            )

        self.assertEqual(popen.call_args_list[1].args[0][-1], "B.mp3")

    def test_previous_skip_uses_playing_track_not_selection(self):
        players = [FakePlayer(), FakePlayer()]
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ), patch("scripts.playlist_tui.subprocess.Popen", side_effect=players) as popen:
            run_tui(
                FakeScreen([ord("G"), 10, ord("g"), ord("p"), ord("q")]),
                [Path("A.mp3"), Path("B.mp3"), Path("C.mp3")],
            )

        self.assertEqual(popen.call_args_list[1].args[0][-1], "B.mp3")

    def test_repeat_track_restarts_current_track_when_enabled(self):
        first_player = FakePlayer()
        second_player = FakePlayer()
        screen = FakeScreen(
            [10, ord("r"), ord("q")],
            on_key=lambda key: first_player.complete() if key == ord("r") else None,
        )
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ), patch(
            "scripts.playlist_tui.subprocess.Popen",
            side_effect=[first_player, second_player],
        ) as popen:
            run_tui(screen, [Path("A.mp3")])

        self.assertEqual(popen.call_count, 2)
        self.assertEqual(popen.call_args_list[1].args[0][-1], "A.mp3")
        self.assertTrue(any("REPEAT TRACK" in line for line in screen.lines))

    def test_track_completion_is_polled_while_filter_is_open(self):
        first_player = FakePlayer()
        second_player = FakePlayer()
        screen = FakeScreen(
            [10, ord("/"), curses.ERR, 10, ord("q")],
            on_key=lambda key: first_player.complete() if key == ord("/") else None,
        )
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ), patch(
            "scripts.playlist_tui.subprocess.Popen",
            side_effect=[first_player, second_player],
        ) as popen:
            run_tui(screen, [Path("A.mp3"), Path("B.mp3")])

        self.assertEqual(popen.call_args_list[1].args[0][-1], "B.mp3")


if __name__ == "__main__":
    unittest.main()
