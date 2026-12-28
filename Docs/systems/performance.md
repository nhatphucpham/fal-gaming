# Performance

## Purpose

The standing rule of the project: **every change is reviewed for
smoothness, performance and energy.** This page says what the three
factors are, how to measure them with the probe, the budget CI holds every
pull request to, and what is still slow. It is about the app as used:
a web build on iPhones and on weak Windows PCs, with the GL Compatibility
renderer.

| Factor | What the user feels | Measured by |
| --- | --- | --- |
| Smoothness | No hitch, no stutter | Frame time (p95, max) and long frames (over 1.5 frames) |
| Performance | A film plays at 60 fps on a weak device | CPU per frame, draw calls, primitives, redraws, nodes and objects, memory, download size |
| Energy | The phone stays cool and the battery lasts | Frames drawn while idle, work while the app is hidden, per-frame work that changes nothing |

## Layer and files

- Layer: tooling and rules; no other system depends on it.
- Code: `Tools/perf_probe.gd` (the probe), `Tools/perf_budget.gd`
  (`PerfBudget`, the budget check), `Docs/perf_budget.json` (the budget),
  `UI/idle_ticks.gd` (`IdleTicks`, the shared idle clock),
  `Systems/App/app_lifecycle.gd` (power saving and the hidden app; see
  [App lifecycle](app_lifecycle.md)).
- CI: the `godot` job in `.github/workflows/ci.yml` runs the probe after
  the tests.

## Data

`Docs/perf_budget.json` has two sections, `headless` and `rendered`, each
mapping scene -> metric -> maximum. The probe reads the section of the way
it runs. Scenes: `studio_idle` and `studio_playing` (the sample screenplay's
poster, then its first seconds). The budget names only metrics the probe emits in
that mode, and never a frame time (`PerfBudget.validate()`; the test
`Tests/perf_budget_test.gd` checks the file).

## How to run the probe

Headless (CPU, redraws, changed frames, nodes, memory):

```bash
godot --headless --path . --script res://Tools/perf_probe.gd -- --budget=Docs/perf_budget.json
```

Rendered, under a virtual display with Mesa's software OpenGL (adds draw
calls, primitives and frames drawn). The rendered numbers and their budget
are for one window size, 360 x 640 (`PerfBudget.RENDERED_WINDOW`), and CI,
this command and the measurements below all use it:

```bash
xvfb-run -a -s "-screen 0 400x700x24" godot --rendering-driver opengl3 --audio-driver Dummy --resolution 360x640 --path . --script res://Tools/perf_probe.gd -- --budget=Docs/perf_budget.json
```

Draw calls depend on the window size (small glyphs share font atlas
textures), so the probe warns at any other size, and with `--budget` it
refuses to check (exit 1). In this window the studio is laid out as on a
phone, with library and inspector closed.

Options after `--`: `--json=<file>` writes the results, `--budget=<file>`
fails (exit 1) on any metric over budget, `--summary=<file>` appends a
Markdown table (CI passes `$GITHUB_STEP_SUMMARY`). The probe also fails on
any error logged while it runs. It uses a fixed seed, its own save and
settings files (deleted at the end) and 60 fps. It is not part of
`Tools/build_and_test.sh` or `.bat`: run it before and after a change.

## Reading the numbers

| Metric | Meaning | Notes |
| --- | --- | --- |
| `cpu_ms_per_frame` | CPU time of the whole process per frame, from `/proc` | Headless: the app's own work. Rendered: includes Mesa drawing in software, so not comparable |
| `cpu_percent_of_one_core` | The same, as a share of one core | |
| `frame_ms_p95`, `frame_ms_max`, `long_frames` | Frame times and frames over 25 ms | Smoothness; only meaningful on the device. Never budgeted |
| `redraws_per_sec` (and `_by_class`) | `draw` signals a second: canvas items that re-recorded their drawing | Each costs GDScript time; the by-class list says who |
| `frames_changed_share` | Headless, `studio_idle` only: share of frames after which something on screen changed | What low processor mode must draw; 1.0 means every frame |
| `frames_drawn_share` | Rendered only: frames the renderer drew / frames processed | Below 1 when low processor mode skips frames; needs a machine that draws every frame in time |
| `draw_calls_max`, `primitives_max`, `render_objects_max` | The most in one frame | Draw calls cost most on phones and in WebGL |
| `nodes`, `objects`, `static_memory_mb`, `video_memory_mb`, `rig_meshes` | Size of the scene and memory | |

## The budget

Budgets are set from measurements after a change: draw calls, primitives
and nodes about +5%, redraws per second about +15%, and `cpu_ms_per_frame`
about 2.5 times the local number, since CI machines are slower and noisy:
the CPU budget is a tripwire for gross regressions, not a measurement.
The share of changed frames is set from what it must be: a stopped film
changes nothing. Frame times are never budgeted.

A budget is **lowered** in the pull request that makes things better, to
the new numbers with the same margins. It is **never raised** without a
written reason in the pull request description (what got heavier, why it
is worth it, and the before and after numbers).

## The rules

The rules for code are in `Docs/conventions.md`, section 11 (smoothness,
performance and energy). In short: draw only when the picture changes,
write only values that changed, batch many small shapes into one mesh,
stop what is hidden, put idle animation on the shared ticks, stop loops
when the app is hidden, and report the probe's before and after in every
pull request (`.github/pull_request_template.md`).

How the pieces work:

- A stopped film draws nothing: low processor mode
  (`application/run/low_processor_mode`, see [App lifecycle](app_lifecycle.md))
  skips the frames in which nothing changed. A playing film turns the mode off.
- `IdleTicks` cuts real time into 33 ms steps for whatever is animated while
  nobody does anything, so that all of it changes in the same frames.
- Shapes are recorded into one triangle array per canvas item (`MeshCanvas`,
  `UI/mesh_canvas.gd`; the figures in the native `ShapeCanvas`), since the GL
  Compatibility renderer gives every polygon, line, arc and circle its own
  draw call (only rects batch).
- Scenery (`StageBrush`) is kept as meshes with colours in bytes and indices in
  two (`MeshCanvas.add_to`), and round opaque shapes get their soft edge in
  one ring (`draw_soft_polygon`). In the browser memory that was asked for once
  is never given back, so the largest moment counts, not only what stays.
- The timeline's strip is one mesh; while a film plays only the playhead moves.
- The library's pictures are painted one at a time, only those in sight, only
  while no film plays, and are kept (`StillPainter`). The panels it needs are
  not in the tree while they are closed.
- While the app is hidden the tree pauses and the sound is held.

## Measurements

The sample screenplay on the build machine; rendered with Mesa's llvmpipe
under xvfb at 360 x 640, where frame times are meaningless.

| Scene | Metric | One desk (2026-12-28) | Library and inspector |
| --- | --- | ---: | ---: |
| studio_idle | draw calls | 229 | 227 |
| studio_idle | primitives | 84k | 85k |
| studio_idle | nodes | 98 | 102 |
| studio_playing | draw calls | 245 | 243 |
| studio_playing | CPU ms per frame (headless) | 3.6 | 3.8 |
| both | redraws and frames changed at rest | 0 | 0 |

Buffers of one scene at 1280 x 720, before and after scenery became shared
meshes (2026-12-28):

| Scene | Before, MB | After, MB |
| --- | ---: | ---: |
| old forest | 58.5 | 14.0 |
| old forest, a long walk | 174.7 | 14.0 |
| old forest from the sky | 168.5 | 10.1 |
| village | 1.6 | 0.9 |

## How to extend

- Run the probe headless and rendered before and after the change; put
  both in the pull request's Performance section.
- Lower the budget when the numbers went down.
- A new scene in the probe goes into `PerfBudget.SCENES` and gets a budget
  in both sections.

## Tests

- `Tests/perf_budget_test.gd`: the budget file parses and names only
  scenes and metrics the probe emits; the over-budget check fails when it
  should; CI, `Docs/build.md` and this page run the rendered probe at
  `PerfBudget.RENDERED_WINDOW`.
- `Tests/idle_frames_test.gd`: the studio at rest changes no frame. It counts
  frames with `RenderingServer.has_changed()` and draws by hand in between, so
  it runs headless.
- `Tests/app_lifecycle_test.gd`: the hidden app and the power switch.

## Known limits

- CI has no GPU and no iPhone: real frame rates, frame times and battery
  use must be checked on a device. llvmpipe's numbers show only what is
  drawn, not how fast a phone draws it.
- `cpu_ms_per_frame` on CI is noisy; its budget only catches gross
  regressions.
- Remaining hot spot: each label and drawn string is its own draw call or two
  (outline, fill), and text between shapes splits batches.
