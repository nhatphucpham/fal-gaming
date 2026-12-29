#!/usr/bin/env python3
"""Films a screenplay (Screenplays/*.txt) into an MP4.

    python3 Tools/render_screenplay.py Screenplays/ke_giu_cua_ai.txt film.mp4

Three steps: Godot lists the voice lines the script needs; the ones not in
the voice cache yet are fetched from the TTS service (key in FALEMAG_TTS_KEY,
never printed). ElevenLabs lines cost credits: a stand-in reads them unless
--studio-voices is given, which needs VIENEU_STUDIO_KEY too. Then Godot plays the script in Movie Maker mode and ffmpeg encodes
it. Needs `godot` and `ffmpeg` on the PATH (or --godot, --ffmpeg); without a
screen (Linux server) also `xvfb-run`. See Docs/systems/stage.md.
"""

import argparse
import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request

PROJECT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OVERRIDE = os.path.join(PROJECT, "override.cfg")
SCENE = "res://Scenes/Stage/stage_movie.tscn"
ATTEMPTS = 5
LIST_TIMEOUT_SEC = 120
STUDIO_TIMEOUT_SEC = 180


def wav_bytes(pcm, rate):
    """A mono 16-bit WAV file around raw samples, as VoiceWav writes it."""
    header = b"RIFF" + struct.pack("<I", 36 + len(pcm)) + b"WAVEfmt "
    header += struct.pack("<IHHIIHH", 16, 1, 1, rate, rate * 2, 2, 16)
    return header + b"data" + struct.pack("<I", len(pcm)) + pcm


def fetch_studio(base_url, key, studio_key, body):
    """An ElevenLabs line. Asked for again only when the service was busy: anything else may cost again."""
    request = urllib.request.Request(
        base_url.rstrip("/") + "/v1/audio/speech",
        data=json.dumps(body).encode("utf-8"),
        headers={"Content-Type": "application/json", "Authorization": "Bearer " + key, "X-VieNeu-Studio": studio_key, "User-Agent": "falemag-render"},
    )
    for attempt in range(ATTEMPTS):
        try:
            with urllib.request.urlopen(request, timeout=STUDIO_TIMEOUT_SEC) as answer:
                return answer.read()
        except urllib.error.HTTPError as error:
            if error.code != 429 or attempt == ATTEMPTS - 1:
                sys.exit("ElevenLabs line refused (%d): %s" % (error.code, error.read().decode("utf-8", "replace")[:300]))
            time.sleep(float(error.headers.get("Retry-After") or 2 ** attempt))
        except OSError as error:
            sys.exit("ElevenLabs line lost (%s). Wait a minute, then run this again: lines already read cost nothing more." % error)


def fetch(base_url, key, body):
    request = urllib.request.Request(
        base_url.rstrip("/") + "/v1/audio/speech",
        data=json.dumps(body).encode("utf-8"),
        headers={"Content-Type": "application/json", "Authorization": "Bearer " + key, "User-Agent": "falemag-render"},
    )
    for attempt in range(ATTEMPTS):
        try:
            with urllib.request.urlopen(request, timeout=120) as answer:
                return answer.read()
        except urllib.error.HTTPError as error:
            if error.code not in (429, 500, 502, 503) or attempt == ATTEMPTS - 1:
                raise
            time.sleep(float(error.headers.get("Retry-After") or 2 ** attempt))
        except urllib.error.URLError:
            if attempt == ATTEMPTS - 1:
                raise
            time.sleep(2 ** attempt)


def list_voices(godot, script, folder, studio_voices):
    listing = os.path.join(folder, "voices.json")
    result = subprocess.run(
        [godot, "--headless", "--path", PROJECT, SCENE, "--", script, "--list-voices", listing] + (["--studio-voices"] if studio_voices else []),
        capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=LIST_TIMEOUT_SEC,
    )
    if result.returncode != 0 or not os.path.exists(listing):
        sys.exit(result.stderr.strip() or "Godot could not read the screenplay")
    with open(listing, encoding="utf-8") as file:
        return json.load(file)


def fetch_missing(plan):
    """Puts every line not voiced yet into the voice cache."""
    os.makedirs(plan["cache_dir"], exist_ok=True)
    missing = {}
    for line in plan["voices"]:
        name = line["key"] + ".wav"
        if not any(os.path.exists(os.path.join(plan[where], name)) for where in ("cache_dir", "bundled_dir")):
            missing[name] = line
    if not missing:
        return
    key = os.environ.get("FALEMAG_TTS_KEY", "").strip()
    if not key:
        print("No FALEMAG_TTS_KEY: %d lines will have subtitles only" % len(missing))
        return
    studio_key = os.environ.get("VIENEU_STUDIO_KEY", "").strip()
    if not studio_key and any(line["is_studio"] for line in missing.values()):
        sys.exit("VIENEU_STUDIO_KEY is not set")
    # Those that cost come last, when the others are known to work.
    for index, (name, line) in enumerate(sorted(missing.items(), key=lambda item: item[1]["is_studio"]), 1):
        body = line["body"]
        print("Voice %d/%d: %s" % (index, len(missing), body["input"][:60]), flush=True)
        pcm = fetch_studio(plan["base_url"], key, studio_key, body) if line["is_studio"] else fetch(plan["base_url"], key, body)
        with open(os.path.join(plan["cache_dir"], name), "wb") as file:
            file.write(wav_bytes(pcm, plan["sample_rate"]))


def film(args, plan, script, folder):
    movie = os.path.join(folder, "film.avi")
    scale = args.short_side / min(plan["width"], plan["height"])
    # Movie Maker films at the project's window size, which only this file
    # beside project.godot can change for one run. Even
    # sizes only: H.264 needs them.
    width, height = (round(plan[side] * scale / 2) * 2 for side in ("width", "height"))
    command = [
        args.godot, "--path", PROJECT, "--rendering-driver", "opengl3",
        "--write-movie", movie, "--fixed-fps", str(args.fps), "--disable-vsync", SCENE, "--", script,
        # Drawn larger and shrunk on the graphics card, which smooths the outlines.
        "--oversampling", str(args.oversampling),
    ]
    if sys.platform.startswith("linux") and not os.environ.get("DISPLAY"):
        command = ["xvfb-run", "-a", "-s", "-screen 0 %dx%dx24" % (width, height)] + command
    print("Filming at %dx%d" % (width, height), flush=True)
    if os.path.exists(OVERRIDE):
        sys.exit("%s exists: another film is being made, or remove it" % OVERRIDE)
    try:
        with open(OVERRIDE, "w", encoding="utf-8") as file:
            file.write("[display]\nwindow/size/window_width_override=%d\nwindow/size/window_height_override=%d\n" % (width, height))
            # Movie Maker packs each picture as a JPEG; ffmpeg does the real work.
            file.write("[editor]\nmovie_writer/video_quality=1.0\n")
        log = subprocess.run(command, capture_output=True, text=True, encoding="utf-8", errors="replace")
    finally:
        os.remove(OVERRIDE)
    problems = [line for line in (log.stdout + log.stderr).splitlines() if "ERROR" in line or line.startswith("Stage:")]
    print("\n".join(problems))
    if log.returncode != 0 or not os.path.exists(movie):
        sys.exit("Filming failed")
    # The JPEGs have the colours of old television; players take a film this
    # large to have those of HD, and would show the reds and greens shifted.
    colours = "scale=in_color_matrix=bt601:in_range=full:out_color_matrix=bt709:out_range=limited,setparams=color_primaries=bt709:color_trc=bt709:colorspace=bt709"
    subprocess.run(
        [args.ffmpeg, "-y", "-loglevel", "error", "-i", movie, "-vf", colours,
         "-c:v", "libx264", "-preset", "slow", "-tune", "animation", "-crf", str(args.crf), "-aq-mode", "3", "-refs", "4", "-pix_fmt", "yuv420p",
         "-color_range", "tv", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
         "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-movflags", "+faststart", args.output],
        check=True,
    )


def main():
    parser = argparse.ArgumentParser(description="Film a screenplay into an MP4.")
    parser.add_argument("screenplay")
    parser.add_argument("output", help="the .mp4 to write")
    parser.add_argument("--short-side", type=int, default=1080, help="pixels of the frame's shorter side (default 1080)")
    parser.add_argument("--fps", type=int, default=30)
    parser.add_argument("--crf", type=int, default=12, help="H.264 quality, lower is better")
    parser.add_argument("--oversampling", type=int, choices=(1, 2), default=2, help="draw this many times larger, for smooth outlines; 1 for a quick look")
    parser.add_argument("--studio-voices", action="store_true", help="have ElevenLabs voices read their lines, which costs credits")
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--ffmpeg", default="ffmpeg")
    args = parser.parse_args()
    for tool in (args.godot, args.ffmpeg):
        if shutil.which(tool) is None:
            sys.exit("Not found: %s" % tool)
    script = os.path.abspath(args.screenplay)
    with tempfile.TemporaryDirectory() as folder:
        plan = list_voices(args.godot, script, folder, args.studio_voices)
        fetch_missing(plan)
        film(args, plan, script, folder)
    print("Wrote %s" % args.output)


if __name__ == "__main__":
    main()
