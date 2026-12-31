# Studio

## Purpose

The film studio a writer works in, and the loading screen before it: opens,
plays, writes and hands out films. It performs nothing itself (see
[Stage](stage.md)) and does not know a script's grammar (see
[Screenplay](screenplay.md)).

## Layer and files

- Layer: presentation. Code: `Scenes/Studio/`, `Scenes/Boot/`,
  `Assets/Fonts/`, `Assets/Boot/`.
- `StudioFilm` is the open film: its script and the scripts before it,
  playing, looking at a moment, undo and redo. `StudioScreen` extends it with
  what is around the picture and hands every change to it.
- `StudioScreen` lays out, on a wide window: the header; `ToolRail`, the tabs
  of `LibraryPanel` beside them; `StudioBoard`, which holds the picture, its
  zoom and the tools for what is chosen; `Inspector` on the right;
  `StudioTransport` and `FilmTimeline` below. On a tall one the tabs lie at
  the bottom, and library or inspector take the timeline's place while open.
- `StudioDesk` puts the panels at their sides; `DeskLayout` keeps where and
  how large, in `user://studio_layout.json`. `PanelGrip`, `DropZones` and
  `DeskSplitter` are what the hand meets.
- `LibraryShelves` says what each tab offers (`LibraryItem`: a line for the
  script, with a picture or an icon), `LibraryCard` shows one. `ScriptPanel`
  is the tab with the script itself. `FilmAdder` writes what was picked into
  the script.
- The tab "Đồ vật" has every prop: those brought as files first, then what can
  be carried, then what stands in a place. "Thêm đồ vật" above them opens
  `PackListSheet`. A prop that was kept is shown there at once, on a wide window
  also when its file was dropped while another tab was open.
- `StillPainter` paints the little pictures (`StillPicture`) with a stage of
  its own, one after the other. They are kept as large as they are shown, up
  to `MAX_KEPT_BYTES`, and painted again where they are shown larger. The
  stage is put away when nothing is left to paint or a film plays.
- `Inspector` shows the chosen character (`ActionGrid`, the way they look, the place), step
  (`StepFields`) or, with nothing chosen, the scene. The same `StudioFields`
  stand on a page of their own as a `StudioForm`.
- `StagePicture` shows a stage with smooth edges. `StageHands` lies over it and
  takes taps and drags; `StageBlocking` writes where somebody was put into the
  script.
- `FilmTimeline` draws the film and takes the hand; `TimelineBlocks` says where
  each step lies, `TimelineRange` is the bar that moves the view. `FilmCutter`
  turns a drop into lines of the script. `FilmVoices` keeps the voices by line
  and has the missing ones made; see "Voices, line by line".
- `FilmOutline` names and times the scenes of a planned `StageTimeline`.
- Pages over the desk are `StudioSheet`s: `HomePage` (new films, the ones on
  this device, which can be deleted there), `ScreenplayBuilder` and its forms,
  `PackSheet`, `PackBatchSheet` and `PackListSheet` (see [Props from files](prop_packs.md)),
  `SoundSheet` (the user's music and sounds, see [Audio](audio.md)), which opens
  from "Thêm nhạc, âm thanh" above the sounds or when sound files are dropped
  on the window.
- `CharacterViewer` shows a character and what it can do, changes it and makes
  new ones. `CharacterShelf` keeps the writer's own in `user://characters.txt`,
  one "Nhân vật" line each. `ActionPreview`
  writes the little script for each action, `CharacterPicker` with
  `CharacterCard` offers the characters by their looks (only the cards in
  sight have a figure), `CharacterSamples`
  (`Data/Screenplay/samples.tres`) says who there is.
- `UpdateSheet` is the page of a newer version, opened from the header's yellow
  button (seen only while there is one) or the settings; see
  [App updater](app_updater.md).
- `StudioTheme` (colours, fonts, control styles), `StudioIcons` (SVG paths) and
  `StudioKit` (buttons, chips, switches, rows).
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
  scene, playing on if it was.
- The timeline fits the film to its width, down to 11 px a second; below that
  it scrolls and follows the playhead. See "On the timeline".
- A tap on a character chooses them: a frame, their tools over the picture and
  the inspector. A tap beside them lets them go; with nothing chosen a tap
  plays, and while playing it pauses.
- A character dragged on the picture, moved by the inspector's slider or
  dropped from the library stands there: the script's step that brought them gets `chỗ N`
  ("Lan vào từ trái tới chỗ 25"), or a new step is written ("+ Lan đứng sẵn
  chỗ 25", "Lan đi tới chỗ 25"). In the middle of a blow or a fall the
  place goes to that step ("Lan chém Hùng chỗ 25"): there they strike or land,
  in reach or not. They move along the ground only. The film stays
  at that step (`StageMoment`), stopped, in the voices it has. Whoever had no
  place in writing and would make room gets theirs written too. On the poster it is where they
  first stand in the film.
- What is tapped in the library goes to the moment shown: a step, a character
  (one who is there is only chosen), the scene's place, or a whole scene after
  this one. A step can be dragged onto the timeline or, when it is about
  somebody, onto that character; one that needs somebody and was dropped
  nowhere goes to the chosen one, or to one who is there.
- "Hướng nhìn" in the inspector turns the chosen character left, right, to the
  front or the back from the moment shown on; the way they are turned is lit.
  Over the picture one tool changes left and right, another, while
  the inspector is closed, goes through front, back and side. A turn still going on is changed, not followed by another.
  Animals and riders have left and right only.
- An action picked in the inspector takes the place of what the character does
  at that moment, or is a new step.
- A field of the inspector is written at once, a text once it is left. After a
  choice the fields are filled again first (`StudioFields`), so what is lit and
  offered fits it and what no longer fits is not written.
- A prop held out or lowered again needs a holder: with none chosen it is
  whoever had it last in the scene, else who did something last. Animals and
  riders are not offered.
- A choice that needs another one brings it along (`StepFields._complete()`):
  a shot of a prop, an effect on somebody, an action the new character can do.
  Every choice must leave a step the parser takes.
- A line tapped in the script panel is chosen and shown; what the last change
  wrote is lit. A line that cannot be performed says why and is mended by a tap.
- Dots on a panel drag it: the tabs to any side (top or bottom on a tall
  window), the inspector left or right, the timeline top or bottom. The bar at
  the edge of a panel changes its size. A double click on the
  dots brings the first layout back. Tall and wide windows are laid out apart.
- The header's undo (Ctrl+Z) and redo (Ctrl+Shift+Z, Ctrl+Y) go through every
  change since the film was opened. Delete removes what is chosen.
- The film worked on last is open at the start.
- Drags use `DragGesture`, not Godot's drag and drop, which asks the window
  where the mouse is and loses a finger.
- The picture is drawn at twice its size and scaled down (`StagePicture`),
  because films matter more here than speed: figures are filled shapes with
  jagged edges, and the Compatibility renderer has no 2D antialiasing. That is
  four times the pixels while playing, at most 4K. A stopped film is drawn
  again only when something else on the screen changes.
- Space plays, left and right change scene, Escape ends the large picture;
  not while a page lies on top.
- The stage inside the studio has the engine's font
  (`StudioTheme.make_film_theme()`), as a finished film does.
- The strip is one mesh and is redrawn only when the scene changes; while
  playing only the playhead moves. Paused, nothing is drawn.

## On the timeline

- The ruler is dragged to look at any moment; a playing film goes on from there.
  Going on within a scene performs only what lies between, going back performs
  the scene again up to there, a little each frame (`StageView.start_seek`,
  `go_on_seeking`); until then the last picture stays (`StagePicture.hold`) and
  nobody is painted. A scene gone to is shown the same way.
- A change of the script (a step added, moved or removed, somebody placed or
  turned, undo, redo) is shown the same way: the script, the timeline and the
  panels change at once, the picture follows. The next change, or play, does
  not wait for it. While `StudioFilm.is_looking()`, `stage.time` is only on
  its way: the moment worked on is `get_moment()`. Whatever needs people in
  their places (a hand on the picture, a character added or flipped, the
  export page)
  calls `_settle()` first, which does wait; nothing else should.
- The magnifiers, Ctrl and the wheel, or two fingers zoom, from the whole film
  to 200 px a second. The wheel, an empty place or the bar below move the view.
- A tap on a step chooses it and goes there; Delete removes it.
- A dragged step goes to another moment, also of another scene. Steps follow
  one another in a script, so the moment becomes (`FilmCutter.How`):
  - a place in the order, for what takes turns (lines, actions, title cards,
    pauses) let go between two steps, or over one it cannot go along with: two
    voices, or two actions of one character;
  - `+1.5` after the step it is let go over, for everything else;
  - a pause before it, when it is only put later than it was; within a fight
    "+1.5" instead, because a pause would end the fight.
- The "+" steps after a step move with it, and stay when it is removed. A
  drop snaps to where something begins, ends or strikes.
- While something is dragged, guide lines run from the ruler through every
  track, with the time to a tenth of a second: solid at the edge that is held,
  dashed at the other. Where a step takes its turn between two others, the
  yellow line and its time say where it lands.
- A step from elsewhere, such as a library, is held over the timeline with
  `StudioScreen.hold_step(text, at)`, written with `drop_step(text, at)` and
  forgotten with `cancel_step()`. `text` is a line of a script, `at` a global
  point.
- The right edge of an action, an effect or a pause gives it a time ("trong 3
  giây"), that of music or of a background sound ends
  it ("Nhạc: tắt", "Âm thanh nền: tắt"). A line lasts as long as its voice.
- A scene is dragged between others, with its lines and remarks.
- Let go well above or below the timeline, a step or scene is taken out.
- Each of these is one step for undo, saved at once; the film stays at its time
  and the timeline at its view. A change that leaves no script is refused.

## Voices, line by line

- A film just opened or changed is shown at once, in the voices kept on the
  device. `FilmVoices` has the others made in the order of the script, from its
  first line on, and asks the service for no more than `max_parallel` at a
  time: a script changed meanwhile goes on with its own lines, and nothing
  waits behind lines that are gone. A line the service had no time for
  (`BUSY_ERRORS`) is asked for once more, last.
- Each voice joins the film as it comes, also while it plays
  (`StageView.take_voices`): the line gets its real length and what follows
  moves, on the timeline too. What has begun never changes, so a voice for a
  line before the moment shown waits until the film goes on from there
  (`StudioFilm._take_late_voices`). Nothing moves while a hand holds the ruler
  or a step.
- How far it is stands with the lines: on the timeline's "Thoại" track a count
  with a bar in place of the name, a line still waiting pale, the one being made
  framed, a silent one grey; in the script panel a count with a bar, and at the
  end of each line a ring, a half full ring, a tick or a dash. The status under
  the picture says it too unless it has something else to say.
- The page that films needs every voice, so it waits for them and shows the
  same count. It works on a script read anew, because the studio's stage goes
  on planning its own.

## Settings and silent lines

- "Cài đặt" (`SettingsSheet`, opened by `StudioScreen.open_settings()`) is
  where the person pastes the voice service's key, kept on the device, and
  hears a test line. Closing it after that opens the film again with its
  voices.
- When lines have no voice, the status under the picture (in
  `CharacterViewer`, at the bottom) says why. A tap on it opens the settings.

## Looking at characters

- The person among a chosen character's tools opens `CharacterViewer` at that
  character; "Tạo mới" above the library's characters opens it too.
- "Chỉnh đồ" opens `ActorForm`. A change of looks or weapon is kept at once,
  where the character lives (`CharacterSamples.Home`): one of the film's cast
  in the film, one of the writer's own on the shelf; a changed sample becomes
  one of the writer's own. The line above the buttons says which.
- "Tạo mới" makes a character of the writer's own, "Vào phim" adds the one
  shown to the film's cast, under a free name. The film and the shelf do not
  follow each other afterwards.
- A change the script cannot live with (a child who fights) is not made in the
  film. All that was changed in the film is one step for the desk's undo.
- These buttons have words, unlike the desk's tools: what they do is kept.
- It lists every action the character can do, faces, moods to speak in, skills and
  effects, all from the vocabulary and `StudioChoices.get_actions()`. A tap
  plays one, over and over; after `MAX_REPEATS` it stops by itself.
- Lines are spoken: both default voices in every mood are bundled, other
  voices come from the [Voice](voice.md) service. While one is fetched the
  character already moves, then begins again with the voice.
- Speeds 1, 1/2 and 1/4. Actions the rig draws from more sides
  (`SideMoves.keeps_facing`) can be seen from the front, some from behind too;
  for the others the button is dimmed.
- Fights are against a sparring partner, who can be sent away. Under the
  picture stands the line to write in a script.
- Samples: the known characters, then one for every body, weapon, people,
  animal and mount none of them shows. New words of the vocabulary turn up by
  themselves.
- The viewer steps its stage itself (`StageView.advance`), so slow motion
  slows down everything that follows the stage's clock.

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
| `StudioScreen.put_actor(name, x)` | method | Stands somebody at `x` from the moment shown on, in the script |
| `StudioScreen.undo()`, `redo()` | methods | Takes the last change of the script back, makes it again |
| `StudioScreen.add_item(item, at)`, `add_scene()` | methods | What the library does |
| `StudioScreen.open_home()`, `edit()` | methods | The first page, the script on a full page |
| `StudioScreen.is_opening` | property | A script is being read |
| `StudioScreen.open_viewer(name)` | method | The page of characters, at one of the film's |
| `CharacterShelf.list_actors()`, `save(actor, old_name)`, `remove(name)` | static methods | The writer's own characters |
| `CharacterViewer.show_actor(actor, home)`, `show_cue(cue)`, `step_action(by)` | methods | Another character keeps the action if it can |
| `ActionPreview.write(cue)` | method | The script that shows one action |
| `FilmTimeline.show_film(plan, outline)`, `show_time(time)` | methods | |
| `scene_picked(line_number)` | signal | Of `FilmTimeline` |
| `StudioScreen.look_at_time(time, is_final)` | method | Any moment; not final while the hand is down |
| `StudioScreen.move_step(cue, drop)`, `resize_step(cue, end)`, `remove_step(cue)`, `move_scene(line, before)`, `remove_scene(line)` | methods | What the timeline's hands do |
| `FilmCutter.find_drop(plan, cue, time, snap_sec)`, `move`, `resize`, `end_loop`, `remove` | static methods | Where a step would go, and writing it |

## How to extend

- Something for the library: a shelf in `LibraryShelves`; a ready scene is a
  file in `Screenplays/Scenes/`, a tab a row in `LibraryShelves.TABS`.
- A tool for what is chosen: a row in `StudioScreen._list_actor_tools()` or
  `_list_step_tools()`.
- A sample character: a "Nhân vật" line in `Data/Screenplay/samples.tres`.
- An action that needs something to happen first: `ActionPreview.BEFORE`.
- A panel: an id and its sides in `DeskLayout`, a grip from
  `StudioDesk.make_grip()`, a line in `StudioDesk._get_controls()`.
- An icon: a path in `StudioIcons.PATHS`, on a 24 by 24 grid.
- A track: a row in `FilmTimeline.TRACKS`.
- Something heavy to load: a step in `BootScreen.STEPS`. The shares add up to
  just under 1.

## Tests

`Tests/studio_test.gd`: the loading screen, the outline, changing scene, and
the desk on a phone, a taller phone and a wide window. The pages are in
`Tests/screenplay_draft_test.gd`. `Tests/studio_drag_test.gd`: characters and
panels dragged with the pointer's own events, what is written, undo, and the
layout kept.

`Tests/studio_layout_test.gd`: everything on every shelf can be performed; the
library, the inspector, the tools, the script panel and the first page, and the
panels on a phone.

`Tests/studio_cut_test.gd`: "+1.5", every kind of drop and the lines it writes,
a real film shuffled at random, and the timeline used by pointer and fingers.

`Tests/film_voices_test.gd`: the order voices are asked for in, a script changed
meanwhile, a busy and a missing service, voices coming at random while films
play, and what the studio shows of it.

`Tests/character_viewer_test.gd`: every sample with everything it is offered,
the page of characters, and what is kept where.

## Known limits

- The library's pictures need a renderer; headless there are none.
- A touch screen shows no hint for an icon.
- Sounds, camera moves, title cards and lines have no length to drag.
- A change late in a very long scene is seen after a short wait: the scene is
  performed again up to there. Nothing else waits, but touching the picture
  before then does. Scenes with riders and climbs take the longest.
- The window opens 1280 x 720 on a computer.
