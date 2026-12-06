import signal
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts.playlist_tui import find_tracks, next_track_index, player_command, run_tui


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
        class FakeScreen:
            def __init__(self):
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

            def refresh(self):
                pass

            def getch(self):
                return ord("q")

        screen = FakeScreen()
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ):
            run_tui(screen, [])

        self.assertIn("No supported audio files found in this folder.", screen.lines)

    def test_quitting_while_paused_resumes_player_before_terminating(self):
        class FakeScreen:
            def __init__(self):
                self.keys = iter((10, ord(" "), ord("q")))

            def getmaxyx(self):
                return 24, 80

            def keypad(self, _enabled):
                pass

            def timeout(self, _milliseconds):
                pass

            def erase(self):
                pass

            def addnstr(self, _row, _column, _text, _width, _attributes=0):
                pass

            def refresh(self):
                pass

            def getch(self):
                return next(self.keys)

        class FakePlayer:
            def __init__(self):
                self.events = []
                self.running = True

            def poll(self):
                return None if self.running else -signal.SIGTERM

            def send_signal(self, value):
                self.events.append(("signal", value))

            def terminate(self):
                self.events.append(("terminate",))
                self.running = False

            def wait(self, timeout=None):
                return -signal.SIGTERM

        player = FakePlayer()
        with patch("scripts.playlist_tui.curses.has_colors", return_value=False), patch(
            "scripts.playlist_tui.curses.curs_set"
        ), patch("scripts.playlist_tui.subprocess.Popen", return_value=player):
            run_tui(FakeScreen(), [Path("track.mp3")])

        self.assertEqual(
            player.events,
            [
                ("signal", signal.SIGSTOP),
                ("signal", signal.SIGCONT),
                ("terminate",),
            ],
        )


if __name__ == "__main__":
    unittest.main()
