#!/usr/bin/env python3
"""Bakes the lines the page of characters speaks into Assets/Voice.

    FALEMAG_TTS_KEY=... python3 Tools/bake_viewer_voices.py

So the page is heard without a key or a network. Run it after changing
ActionPreview.WORDS_TO_SAY, a mood of ScreenplayVoices or a default voice,
then import the project. Lines already there are kept. Needs `godot` on the
PATH (or in GODOT). See Docs/systems/voice.md.
"""

import json
import os
import subprocess
import sys
import tempfile

from render_screenplay import PROJECT, fetch, wav_bytes

FOLDER = os.path.join(PROJECT, "Assets", "Voice")
BASE_URL = os.environ.get("FALEMAG_TTS_URL", "https://tts.falevon.com")
# QOA: a fifth of the size. Godot fills in the rest of the file.
IMPORT = '[remap]\n\nimporter="wav"\n\n[params]\n\ncompress/mode=2\n'


def main():
    key = os.environ.get("FALEMAG_TTS_KEY", "").strip()
    if not key:
        sys.exit("FALEMAG_TTS_KEY is not set")
    with tempfile.TemporaryDirectory() as folder:
        listing = os.path.join(folder, "voices.json")
        subprocess.run(
            [os.environ.get("GODOT", "godot"), "--headless", "--path", PROJECT, "--script", "res://Tools/list_viewer_voices.gd", "--", listing],
            check=True, timeout=120,
        )
        with open(listing, encoding="utf-8") as file:
            requests = json.load(file)
    for name, body in requests.items():
        path = os.path.join(FOLDER, name + ".wav")
        if os.path.exists(path):
            continue
        pcm = fetch(BASE_URL, key, body)
        with open(path, "wb") as file:
            file.write(wav_bytes(pcm, int(body["sample_rate"])))
        with open(path + ".import", "w", encoding="utf-8") as file:
            file.write(IMPORT)
        print("%s %.1f s %s" % (name[:8], len(pcm) / 2 / body["sample_rate"], {k: v for k, v in body.items() if k in ("voice", "speed", "pitch", "volume", "effort")}), flush=True)


if __name__ == "__main__":
    main()
