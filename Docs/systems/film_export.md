# Film export

## Purpose

Turns the open screenplay into a video file inside the running app ("Xuất
phim" in the studio): nothing to install, no command to type. What is
filmed is the [Stage](stage.md); this only draws, mixes and encodes it.

| Runs on | Encoder | File |
| --- | --- | --- |
| Windows app and editor | Media Foundation, part of Windows 10 and 11 (the N editions need Microsoft's Media Feature Pack) | MP4, H.264 and AAC, in the person's Videos folder under `Falemag` |
| Web, Chrome and Edge, Safari 26 or later | the browser's WebCodecs | MP4, H.264 and AAC (Opus where the browser has no AAC), saved or shared from the page |
| Web, iPhone with iOS 16.4 to 18 | WebCodecs for the pictures; it encodes no sound there, so that stays PCM | `.mov`, H.264 and PCM, a bit larger |
| Linux, macOS | `ffmpeg`, when it is on the PATH | MP4, H.264 and AAC |
| Android app | none yet: the page says so | |

`Tools/render_screenplay.py` stays for servers without a screen.

## Layer and files

- `Native/src/film/`: `FilmTools` (RGBA to I420, sound mix, bytes to the web
  page) and `WindowsFilmWriter` (the MP4 on Windows). Media Foundation is
  looked up at run time, so a Windows without it still starts the app.
- `Systems/Film/`: `FilmEncoder` with `WindowsFilmEncoder`, `WebFilmEncoder`
  and `FfmpegFilmEncoder`; `film_page.js` (WebCodecs and the MP4 writer, put
  into the page when a film starts); `FilmSound`, the sound track;
  `FilmFiles`, names and folders; `FilmTurn`, one film at a time.
- `Scenes/Stage/film_export.gd` (`FilmExport`) films; `Scenes/Studio/export_sheet.gd`
  (`ExportSheet`) is the page.
- Depends on: [Stage](stage.md), [Audio](audio.md), [Voice](voice.md),
  [App lifecycle](app_lifecycle.md).

## Behaviour

- `FilmExport` opens the screenplay on a `StageView` of its own in a
  `StagePicture`, which draws it twice as large and shrinks it on the
  graphics card for smooth outlines. Only the film's own pixels are read
  back, since that is the slow part. It moves the stage one picture at a time
  (1/30 s, or 1/60 s when chosen) with `StageView.advance()`. Each step gives
  one picture and its 1600 or 800 samples of sound, so a slow device takes
  longer and makes the same film.
- The page offers 4K, 1440p, 1080p (the default) and 720p, each drawn twice
  as large: 4K is painted at 7680x4320 (`FilmExport.MAX_DRAWN_PIXELS`), about
  four times the work of 1080p. In a browser 1080p at 30 pictures a second
  is the most.
- The live stage repaints figures, weather and disasters at most 30 times a
  second (`IdleTicks`). While a film moves its stage, `IdleTicks.film_picture`
  makes every picture a step of its own, so they move at 60 too. The clips of
  the background crowd keep their 12 pictures a second.
- During a step `AudioService.film` is set, and everything played goes to
  `FilmSound` instead of the speakers: voice, effects, music
  and the sound of the place with the levels of their buses, the last two
  turned down under a voice, then 4.5 dB louder
  with rounded peaks (about -16 LUFS for the sample). A muted app still
  makes a film with sound. A sound played outside a step, like a button's,
  is not in the film.
- H.264 of one quality all through, so a busy scene takes more bits and a
  still one fewer: `WindowsFilmEncoder.QUALITY` on Windows, `-crf 12` with
  `ffmpeg`. A Windows encoder without that control, and browsers, get a bit
  rate instead, about 12 Mbit/s for 1080p. Measured on Windows in a night of
  rain, a crowd and a fight at 1080p: 45 dB PSNR at 25 Mbit/s, against 40 dB
  at the bit rate alone. Sound is at 192 kbit/s.
- Colours are BT.709, limited range, converted here for every encoder, each
  colour sample on the left one of its two columns, where players expect it.
- The page (`film_page.js`) keeps the film in memory until it is saved, and
  a browser tab in the background stops: the page asks to stay open. It
  holds the screen awake where the browser lets it.
- One film at a time on a computer, whichever app or command makes it
  (`FilmTurn`): who films holds port 47613 of the computer itself, not reachable
  from outside, and tells there which film it is and how far it is. The system
  frees it even after a crash. A second app's page shows that film and goes on when it is
  done; there it can also be stopped, after a question. A second command ends
  with an error that names the film. Should another program have the port, films are
  made without this check, with a warning in the log.
- Closing the app or going back while it films asks first, and the film goes on
  meanwhile.
- On Windows the film is `<name>.part.mp4` until it is done; cancelling
  removes it. Vsync is off meanwhile, and a minimized app goes on filming.
  There it waits for the repaint before each picture; drawn sooner, a cut shows
  the old pictures from the new place.
- Every export writes a file of its own (`FilmFiles.make_part_path()`), so two
  windows may film the same screenplay, and stopping one leaves the other's film
  alone. The film gets its name only when it is done (`make_path()`): one that
  is taken by then becomes "(2)". An unfinished file left by an app that was
  killed stays until the person removes it.
- Windows does not rename a film another program is reading, such as a virus
  scanner. `WindowsFilmEncoder` tries for five seconds, then copies it, and if
  that fails too, or the app is closed meanwhile, leaves the unfinished name on
  it. A complete film is never removed.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `FilmExport.is_available()` | static | Whether this device can film |
| `FilmExport.get_film_size(screenplay, short_side)` | static | The film's pixels |
| `start(screenplay, voices, short_side, fps)` | method | Films, at 30 or 60 pictures a second; add the node to the tree first |
| `cancel()` | method | Stops and removes what was written; so does freeing the node |
| `take_turn(title)` | method | Holds this computer's turn before the voices are made; false while another film is |
| `describe_progress(share)` | method | How far it is and how long it still takes, in words |
| `get_picture()` | method | The picture being filmed, as a texture |
| `progressed(share)`, `finished()`, `failed(reason)` | signals | |
| `stop_asked()` | signal | The person asked in another window of the app; the owner cancels |
| `FilmTurn.look()`, `FilmTurn.ask_to_stop()` | static | The film being made on this computer (`title`, `share`), and to stop it |
| `encoder.path` | property | The finished file; empty on the web |
| `encoder.open()`, `encoder.reveal()` | methods | Open or share it; show its folder or download it |

Without the page, for a check on a machine with a screen:

```bash
godot --path . --script res://Tools/export_film.gd -- res://Screenplays/ke_giu_cua_ai.txt films 720
```

With a job folder, as over MCP, it films in the background: on Windows without
a window (`FilmTools.hide_window()`), elsewhere minimized. The script hides it
before it loads `Tools/film_maker.gd`, which makes the film: its classes take
seconds to load, ten and more on a slow disk. The export page of
the app shows how far it is. Otherwise its window (`Tools/film_window.gd`) names the film, says how far it is and asks
to be left open; the title says the same for a minimized window, and on Windows
so does the bar on its taskbar button. Closing it asks first, while the film
goes on. The window's own drawing never gets into the film, which has a
viewport of its own.

An agent does it over MCP, see [Screenplays for agents](screenplay_agents.md).

## How to extend

- Another platform: a `FilmEncoder` of its own, returned by
  `FilmEncoder.make()`. Its steps must not be coroutines (see the class).
- Another size: `ExportSheet.SHORT_SIDES`, and `FILM_SIZES` in
  `Tools/mcp_server.py`. Another rate: `FilmExport.RATES`; it must divide
  48000. The shape is the screenplay's
  own, from its `Khung:` line: `ngang` gives 1920x1080 or 1280x720.
- Something on the stage that moves by itself must move in `advance()`, not
  in `_process()`, a `Tween` or a `Timer`, which run by the clock on the
  wall; for a slow change of colour use `StageFades`.

## Tests

`Tests/load_order_test.gd`: every weapon has its clips when a film is made with
`Tools/film_maker.gd`, which loads the classes in another order than the app.

`Tests/film_window_test.gd`: the window of `Tools/export_film.gd` names its
film, and stops it only after asking.

`Tests/film_turn_test.gd`: one film at a time, and the page's questions.

`Tests/film_test.gd`: colours, mix, the sample's sound track, names, one title
filmed twice at once, one of the two stopped half way, a name
taken meanwhile, a film held by another program (Windows), fades,
and short films through this machine's encoder, up to 4K upright and at 60
pictures a second. CI runs it on Linux
and, with the encoder required, on Windows (full runs only, see
[Build](../build.md#ci)), where it also films the sample
and keeps the file as the artifact `falemag-windows-film`.

## Known limits

- The browsers' part is tried by hand only (CI has none).
- No choice of folder.
- The whole film is in the browser's memory: about 95 MB a minute at 1080p.
