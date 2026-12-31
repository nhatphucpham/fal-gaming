"""Films one screenplay in the background for Tools/mcp_server.py.

A film takes longer than an agent waits for an answer, so the engine
(Tools/export_film.gd) runs beside the server and writes how far it is into
a small file, which look() reads.

    job = FilmJob(godot, project, text, 1080)
    job.look(20)  # {"state": "filming", "percent": 12, ...}
"""

import json
import os
import shutil
import subprocess
import sys
import tempfile
import time

LOOK_AGAIN_SEC = 0.25
# How long the engine gets to stop by itself and remove what it wrote.
STOP_SEC = 15
LOG_TAIL = 600


class FilmJob:
    def __init__(self, godot, project, text, short_side, folder="", studio_voices=False):
        self.home = tempfile.mkdtemp(prefix="falemag_film_")
        self.started = time.monotonic()
        self.answer = {"state": "starting", "percent": 0}
        script = self._path("script.txt")
        with open(script, "w", encoding="utf-8", newline="\n") as file:
            file.write(text)
        command = [
            godot, "--path", project, "--audio-driver", "Dummy", "--resolution", "160x160", "--script", "res://Tools/export_film.gd", "--",
            script, folder, str(short_side), self.home,
        ]
        if studio_voices:
            command.append("--studio-voices")
        startup = None
        if os.name == "nt":
            # Asks Windows not to show the engine's window even while it loads.
            startup = subprocess.STARTUPINFO(dwFlags=subprocess.STARTF_USESHOWWINDOW, wShowWindow=subprocess.SW_HIDE)
        with open(self._path("log.txt"), "wb") as log:
            # Its own stdin: the engine must not read the client's messages.
            self.process = subprocess.Popen(
                command, stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT, startupinfo=startup,
                creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
            )

    def is_over(self):
        return self.answer["state"] in ("done", "failed", "cancelled")

    def is_running(self):
        self.look()
        return not self.is_over()

    def look(self, wait_seconds=0):
        """How far it is; waits up to that long for the end."""
        until = time.monotonic() + wait_seconds
        while not self.is_over():
            has_ended = self.process.poll() is not None
            self._read()
            if has_ended and not self.is_over():
                self.answer = {"state": "failed", "error": "The engine stopped before the film was done. " + self._read_log()}
            if self.is_over():
                self._leave()
            elif time.monotonic() >= until:
                break
            else:
                time.sleep(LOOK_AGAIN_SEC)
        return self.answer

    def cancel(self):
        """Stops it and leaves no half film behind."""
        if not self.is_over():
            open(self._path("stop"), "w").close()
            self.look(STOP_SEC)
        if not self.is_over():
            self.process.kill()
            self.answer = {"state": "cancelled"}
            self._leave()
        return self.answer

    def _read(self):
        try:
            with open(self._path("state.json"), encoding="utf-8") as file:
                answer = json.load(file)
        except (OSError, ValueError):
            return  # Not there yet, or being written.
        answer["seconds_so_far"] = round(time.monotonic() - self.started)
        self.answer = answer

    def _read_log(self):
        with open(self._path("log.txt"), encoding="utf-8", errors="replace") as file:
            return file.read()[-LOG_TAIL:].strip()

    def _leave(self):
        try:
            self.process.wait(STOP_SEC)
        except subprocess.TimeoutExpired:
            print("Film: the engine had to be stopped", file=sys.stderr)
            self.process.kill()
            self.process.wait()
        shutil.rmtree(self.home, ignore_errors=True)

    def _path(self, name):
        return os.path.join(self.home, name)
