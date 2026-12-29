# Architecture

- `project.godot` defines the project. It uses the GL Compatibility renderer on
  desktop and mobile so the app runs on low-end hardware. The base viewport
  is 720 x 1280 portrait with `canvas_items` stretch and `expand` aspect: a
  taller phone gets more height and a landscape window more width, which the
  studio lays out its own way. Phones are held
  in portrait. Touch reaches the app as emulated mouse events
  (`emulate_mouse_from_touch`, on by default), so input has one code path.
- `Scenes/Boot/boot_screen.tscn` is the scene the project starts with: the
  loading screen, which opens `Scenes/main.tscn` (see
  [Studio](systems/studio.md)).
- `Scenes/main.tscn` holds the app: `Main` (`Scenes/main.gd`) sets the locale
  and opens the studio, the only screen, in a `CanvasLayer`. Screens are built
  in code.
- `Scenes/Studio/` is the studio, with its own theme, icons and fonts (see
  [Studio](systems/studio.md)); `Scenes/Stage/` performs a screenplay (see
  [Stage](systems/stage.md)); `Scenes/SideRig/` draws the side-view figures and
  their animals (see [Side rig](systems/side_rig.md) and
  [Beasts](systems/beasts.md)) with the native `ShapeCanvas`. `Scenes/Dev/`
  holds developer pages only (`voice_demo.tscn`) and is not exported.
- `Systems/` holds GDScript services and data scripts, one folder per system:
  `Screenplay/` reads, writes and keeps scripts (see
  [Screenplay](systems/screenplay.md) and, for JSON, templates and the MCP
  server, [Screenplays for agents](systems/screenplay_agents.md)); `Film/` makes
  video files of them (see [Film export](systems/film_export.md)); `Audio/`,
  `Voice/` and `App/` hold the autoloads below; `App/` also has the
  [App updater](systems/app_updater.md), a node of the studio.
- `Screenplays/` holds the sample screenplays (`.txt`), `Templates/` whole
  films to start from and `Scenes/` single scenes for the studio's library.
- `Data/` holds content as typed `.tres` resources: `Data/Screenplay/` (the
  words a screenplay can use, the sample characters, the agents' guide),
  `Data/Audio/sounds.tres` (the sound bank) and `Data/SkillLooks/` (how each
  skill looks on the stage).
- `UI/` holds what scenes share: `PressButton`, `MeshCanvas` (many small shapes
  in one triangle array), `Palette` and `IdleTicks`, the clock of idle
  animation (see [Performance](systems/performance.md)).
- `Assets/Sfx/` holds the sounds and 4 music loops as 16-bit mono WAV files,
  `Assets/Ambience/` the sounds of places as OGG, all
  stored with Git LFS. `Assets/Clips/` holds the
  intros and outros of films. `Assets/Voice/` is for voice lines baked into the build,
  named by `Voice.cache_key()` (those of the sample screenplay and of
  the page of characters).
- `Tests/` holds the headless tests run in CI; each system page names its own.
- `Tools/` holds developer scripts that are not exported: `make_sfx.gd` (see
  [Audio](systems/audio.md)), `perf_probe.gd` with `perf_budget.gd` (see
  [Performance](systems/performance.md)), `render_screenplay.py` and
  `export_film.gd` (films on a server), `mcp_server.py` with `agent_bridge.gd`
  (listed in `.mcp.json`), and the Windows installer.
- `Locale/strings.csv` holds every text a user sees (columns `keys,vi,en`),
  imported into `strings.vi.translation` and `strings.en.translation` and
  registered in `project.godot`. `Main` sets `vi` at start since Vietnamese is
  the only language for now. Keys follow the screen (`BOOT_*`, `STUDIO_*`,
  `SOUND_*`).
- `export_presets.cfg` holds export presets. Each preset excludes `Tests/`,
  `Tools/` and `Scenes/Dev/`.

## Autoloads

There are three autoloads. An autoload's name is not known when a script
runs with `--script` (the tests), while its node exists at runtime.

- `Audio` (`Systems/Audio/audio.gd`, class `AudioService`) owns the sound
  players, the mute setting and the web audio unlock. Scripts reach it
  through the static class `Sound` because of the `--script` limit. Only
  presentation code plays sounds.
  See [Audio](systems/audio.md).
- `Voice` (`Systems/Voice/voice_service.gd`, class `VoiceService`) is a
  global service because one request queue, one line cache and one
  online/offline state must serve every scene that speaks. Scenes call
  `Voice` directly; `--script` runs cannot use the `Voice` name, so the
  test creates its own `VoiceService`. See [Voice](systems/voice.md).
- `AppLifecycle` (`Systems/App/app_lifecycle.gd`, class
  `AppLifecycleService`) is global because whether the app is hidden, and
  whether it may save power, concern the whole app, not one screen: while
  the page or app is hidden it pauses the tree and holds the sound, and it
  owns the one switch for low processor mode. Scripts call its static
  `hold_full_frame_rate()`. See [App lifecycle](systems/app_lifecycle.md).

## Native code

What GDScript is too slow for, or cannot reach, is C++ through GDExtension.

- `Native/godot-cpp/` is the godot-cpp submodule (pinned to `10.0.0-stable`,
  Godot 4.7 API).
- `Native/src/` holds the extension sources. `register_types.cpp` registers
  classes with Godot.
- `Native/src/shapes/`: `ShapeCanvas`, which draws the figures.
- `Native/src/film/`: `FilmTools` (colours for encoders) and
  `WindowsFilmWriter` (see [Film export](systems/film_export.md)).
- `SConstruct` builds the sources into `bin/`, and `falemag.gdextension` tells
  Godot which library to load on each platform.

No third-party plugin is included.

## Layers and documentation

Dependencies point one way, as described in [Coding conventions](conventions.md):
the studio uses the stage, the stage uses the screenplay's plan, and a
screenplay knows neither. Each system gets a page in `Docs/systems/`, written
from `Docs/systems/_template.md` when the system is added.
