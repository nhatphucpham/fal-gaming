# Stage

## Purpose

Performs a [screenplay](screenplay.md): characters who act, speak and
fight, effects, places, weather, camera, subtitles and sound, on screen in
the studio or filmed to an MP4. It decides nothing about a story, and it
does not use the battle simulation.

## Layer and files

- Layer: presentation. Code: `Scenes/Stage/`, `Scenes/Studio/`,
  `Tools/render_screenplay.py`.
- `StageTimeline` gives every cue its start, length, places and moment of
  impact before anything plays, from the length of the voices.
- `StageView` runs it: `StageActor` (a figure and its gestures),
  `StageLook` (body, clothes, hair and face on the board's bone rig),
  `StageFace`, `StageHair`, `StageMouth` (the mouth follows the loudness of
  the voice), `StageClips` (gestures as key poses), `StageBackdrop` with
  `StagePlaces` and `StageLight`, `StageWeather`, `StageFx`,
  `StageScreenFx`, `StageCaptions`, `StageCamera` with `StageShots` (which
  shot to take when the script does not say), `StageAudio`.
- `StudioScreen` is the first screen: pick, play and edit scripts.
  `ScreenplayEditor` is a text box of the web page in a browser, so a
  phone's own keyboard types Vietnamese, and a `TextEdit` elsewhere.
- `stage_movie.tscn` is the scene Movie Maker films.
- Depends on: [Screenplay](screenplay.md), [Board](board.md) (rig, poses),
  [Tactics screen](tactics_screen.md) (`TacticsSkillFx`),
  [Audio](audio.md), [Voice](voice.md).

## Behaviour

- Time comes only from `StageView.advance(delta)`, so a film drawn slower
  than real time is the same as the preview.
- A melee action runs up to its target, lands at `impact_at` and steps
  back; ranged ones stay. `đỡ` guards against the next blow only.
- Leaving the camera alone: whoever speaks is framed closer, an action
  frames both sides, everyone else a wide shot. `Máy quay: tự động`
  returns to this.
- `phông xanh`, `phông trắng` and `phông đen` are plain grounds without
  light, shade or scenery, to cut characters out in a video editor.
- Music goes down under a voice (bus `Voice`).
- A stopped stage redraws nothing and releases the full frame rate.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `StageView.open(screenplay, voices := {})` | method | Ready at the beginning, stopped |
| `play()`, `pause()`, `rewind()` | methods | |
| `show_poster()` | method | A still with the cast and the title; `rewind()` before playing |
| `advance(delta: float)` | method | Steps by hand (tests, films) |
| `time`, `timeline.total_seconds` | properties | Seconds |
| `finished` | signal | At the end, once |

## Filming

```
python3 Tools/render_screenplay.py Screenplays/ke_giu_cua_ai.txt film.mp4
```

It fetches the missing voices (the key is `FALEMAG_TTS_KEY`), films with
Godot's Movie Maker and encodes H.264/AAC at about -16 LUFS. Movie Maker takes
its frame size from the project settings only, so the tool writes an
`override.cfg` for the run and removes it; do not run the game from the
same folder meanwhile. 45 s at 1080x1920 take about 4 minutes on 4 cores
without a GPU. Needs Python 3, ffmpeg and, without a display, `xvfb-run`.

## How to extend

| New | Where |
| --- | --- |
| Action | `StageActions.ACTIONS`, a gesture in `StageClips` if it has one |
| Effect | a painter in `StageFx`, its sound in `StageAudio.EFFECT_SOUNDS` |
| Place | a painter in `StagePlaces.PAINTERS` |
| Time of day | `StageLight.TIMES` |
| Weather | `StageWeather.PAINTERS` |
| Mood | `StageFace.MOODS`, its voice in `ScreenplayVoices` |
| Race | `StageLook.RACES` |

Then add its words to the vocabulary.

## Tests

`Tests/screenplay_test.gd` (see [Screenplay](screenplay.md)).

## Known limits

- Films are made on a computer with the tool; the app itself, and the web
  page, only preview.
- Pausing starts the music over; the voice goes on where it was.
- Characters stand on one line, seen three-quarters from the front or from
  the back; there are no props or vehicles but the horse.
