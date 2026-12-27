# Studio

## Purpose

The film studio a writer works in, and the loading screen before it: opens,
plays, writes and hands out films. It performs nothing itself (see
[Stage](stage.md)) and does not know a script's grammar (see
[Screenplay](screenplay.md)).

## Layer and files

- Layer: presentation. Code: `Scenes/Studio/`, `Scenes/Boot/`,
  `Assets/Fonts/`, `Assets/Boot/`.
- `StudioScreen` is the desk: header, picture, `StudioTransport` (clock, play,
  scene steps, sound, large picture), `FilmTimeline`, commands. On a window
  wider than tall the commands stand on the left and `SceneList` on the right.
- `FilmOutline` names and times the scenes of a planned `StageTimeline`.
- Pages over the desk are `StudioSheet`s: `FilmLibrary`, `ScreenplayBuilder`
  and its forms.
- `StudioTheme` (colours, fonts, control styles), `StudioIcons` (SVG paths) and
  `StudioKit` (buttons, chips, switches, rows). The games keep `GameTheme`.
- `BootScreen` is the project's main scene. It loads what is heavy step by
  step, each drawn before it blocks, opens `Scenes/main.tscn` under itself and
  leaves when the first film is ready, after 3 s at most. `FilmLeader` is its
  mark.
- Depends on: Stage, Screenplay, [Voice](voice.md), [Audio](audio.md),
  [App lifecycle](app_lifecycle.md).

## Behaviour

- Colours: pale grounds, petrol ink; yellow for the next thing to press and for what
  plays; red only for filming. Speech, acting, picture and sound have a colour
  each, the same on the timeline and in the script.
- Tools are icons without words; `make_tool_button()` and
  `make_icon_button()` take a hint, shown when the mouse rests on them. Words
  stay on "Xong" in a form, on what a script says and on choices.
- The header's frame button goes through tall, wide and square. It writes the
  script's `Khung:` line, the only place the frame is kept, and stays in the
  scene, playing on if it was. A new film starts in the frame of the one open before.
- The timeline fits the film to its width, down to 11 px a second; below that
  it scrolls and follows the playhead. A tap goes to the scene under it.
- Space plays, left and right change scene, Escape ends the large picture;
  not while a page lies on top.
- The stage inside the studio has the engine's font
  (`StudioTheme.make_film_theme()`), as a finished film does.
- The strip is one mesh and is redrawn only when the scene changes; while
  playing only the playhead moves. Paused, nothing is drawn.

## Loading, from the first pixel

1. On the web, the page shows `index.png` (the boot splash) and a bar, styled
   in the preset's `html/head_include`.
2. The engine's splash, `Assets/Boot/boot_splash.png`: `FilmLeader` at
   progress 0, in the same place and size as in step 3.
3. `BootScreen`.

After changing `FilmLeader` or `StudioTheme`, draw the splash again with
`Tools/make_boot_splash.gd` (the command is in the file). The ground colour is
also in `project.godot`, `export_presets.cfg` and the page of
`ScreenplayEditor`.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `StudioScreen.open_file(file_name)` | method | Opens a script of the shelf |
| `StudioScreen.add_script(text)` | method | Saves a new script on this device and opens it |
| `StudioScreen.go_to_scene(line_number)`, `step_scene(by)` | methods | Stopped stays stopped, playing goes on |
| `StudioScreen.change_ratio()` | method | The next frame, written into the script |
| `StudioScreen.is_opening` | property | A script is being read and its voices gathered |
| `FilmTimeline.show_film(plan, outline)`, `show_time(time)` | methods | |
| `scene_picked(line_number)` | signal | Of `FilmTimeline` and `SceneList` |

## How to extend

- A command: a row in `StudioScreen._add_commands()` with an icon, a
  `STUDIO_*` text and a function that pauses and adds a `StudioSheet`.
- An icon: a path in `StudioIcons.PATHS`, on a 24 by 24 grid.
- A track: a row in `FilmTimeline.TRACKS`.
- Something heavy to load: a step in `BootScreen.STEPS`. The shares add up to
  just under 1.

## Tests

`Tests/studio_test.gd`: the loading screen, the outline, changing scene, and
the desk on a phone, a taller phone and a wide window. The pages are in
`Tests/screenplay_draft_test.gd`.

## Known limits

- "Xuất phim" only says that it is being made. "Mẫu", "Nhập JSON" and
  "Cho agent" are in [Screenplays for agents](screenplay_agents.md).
- A touch screen shows no hint for an icon.
- Jumps go to the start of a scene, not to any moment.
- The window opens 1280 x 720 on a computer; the games keep their tall column
  in the middle.
