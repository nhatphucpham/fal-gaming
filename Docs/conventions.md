# Coding conventions

These rules apply to every change, by people and by AI agents. They serve
seven goals: code that is **easy to extend**, **easy to change**, **clear**,
**easy to understand**, **easy to track and trace**, with **short, clear
comments**, and with **documentation updated for every change in behavior**.

When a rule gets in the way of one of those goals, say so in the pull request
and change the rule in the same pull request. Do not quietly break it.

## 1. Layers

Dependencies point downward only.

| Layer | Place | Owns | Must not |
| --- | --- | --- | --- |
| Studio | `Scenes/Studio/`, `Scenes/Boot/` | The app: opening, changing and exporting films | Change a film in any way but by writing its script |
| Stage | `Scenes/Stage/`, `Scenes/SideRig/` | Performing a planned film: figures, effects, camera, captions, sound | Know the studio, or read the wall clock |
| Systems | GDScript services and data (`Systems/`), C++ (`Native/src/`) | Scripts and their words, planning, voices, sounds, video files | Know a scene |

- A script (text) is the only thing a film is kept in. Whatever the studio
  offers ends up as lines a writer could have typed.
- One system per folder: `Native/src/<system>/` for C++,
  `Systems/<System>/` for GDScript. Shared engine glue (`register_types`)
  stays directly in `Native/src/`. A system only talks to another through that system's public API
  or signals, never through its private members or child nodes.
- Autoloads are for true global services only (voice, logging, save). Each new
  autoload is listed in `Docs/architecture.md` with its reason.

## 2. Easy to extend: data first

- Content (words of a script, characters, sounds, looks) is **data**, not
  code. It lives in `Data/<Kind>/` as typed `Resource` files (`.tres`) whose
  script defines the schema. Adding a skill's look should mean adding a data
  file, not editing a system.
- Behavior that varies by content goes through a **registry**: the system maps
  an id to a handler or a data entry. Do not grow `match`/`switch` statements
  over content types.
- Every piece of content has a stable string id of the form
  `<kind>.<snake_case_name>` (`act.bow`, `place.bamboo`). Ids never change once shipped;
  saved films and logs use ids, never array indexes or
  node paths.
- Tuning numbers (distances, volumes, timings) live in data or in named
  constants, never as literals inside logic.
- Validate data once when it loads (missing ids, out-of-range values) and fail
  with a clear message naming the file and field. Code after loading may trust
  the data.

## 3. Easy to change

- A function does one thing and fits on one screen (about 40 lines). A file
  over about 400 lines is a hint to split the system.
- Keep state in one owner. Other code asks the owner or listens to its
  signals; it does not cache a copy that can drift.
- Prefer composition (child nodes, components, data) over inheritance deeper
  than two levels.
- Do not abstract early: write the second copy, extract on the third.
- Delete dead code and unused files in the change that makes them dead. Never
  leave code commented out; Git keeps history.
- One concern per pull request. Refactors and behavior changes go in separate
  commits so each can be reviewed and reverted alone.

## 4. Clear and easy to understand

- Names say what a thing is or does, in full words: `timeline_scale`, not
  `ts`. Units go in the name when they are not obvious: `_usec`, `_sec`,
  `_px`.
- Booleans read as questions: `is_playing`, `has_target`, `can_move`.
- Functions are verbs (`open_file`), signals are past-tense events
  (`film_picked`, `finished`).
- GDScript is statically typed: every variable, parameter and return has a
  type (`var time: float`, `func seek(to: float) -> void`). Use `:=` only where
  the type is obvious from the right-hand side.
- Return early instead of nesting. Avoid boolean parameters that change what a
  function does; use two functions or an enum.
- Code, identifiers, comments and commit messages are in English. Text the
  user sees is in Vietnamese and goes through translation files, never
  string literals in logic.

### Naming

| Thing | C++ | GDScript |
| --- | --- | --- |
| Class / `class_name` | `PascalCase` (`ShapeCanvas`) | `PascalCase` (`VoiceService`) |
| Function, method | `snake_case` | `snake_case` |
| Variable, member | `snake_case` | `snake_case` |
| Private member | `snake_case`, private (the class default after `GDCLASS` or a `private:` section) | `_snake_case` |
| Parameter | `p_name`; output parameter `r_name` | `name` |
| Constant | `CONSTANT_CASE` (`constexpr`) | `CONSTANT_CASE` |
| Enum type / value | `PascalCase` / `CONSTANT_CASE` | `PascalCase` / `CONSTANT_CASE` |
| Signal | `snake_case`, past tense | `snake_case`, past tense |
| File | `snake_case.h` / `snake_case.cpp` | `snake_case.gd`, `snake_case.tscn` |
| Folder | `snake_case` under `Native/src/` | `PascalCase` at the top level, then `PascalCase` per feature |
| Scene node | — | `PascalCase` (`Stage`, `Transport`) |

C++ follows godot-cpp style: classes register in `register_types.cpp`, use
`GDCLASS`, bind methods with `D_METHOD`, and pair `set_x`/`get_x` (or `is_x`)
for every exposed property.

## 5. The same film every time

A film filmed on a server, exported on a phone and watched in the studio is
the same film.

- What moves on the stage advances only by `StageView.advance(delta)`: no
  `Tween`, no `_process` of its own, no wall clock.
- Chance comes from a generator seeded by the script or the step, never from
  `randi()` or `randf()`.
- Iterate in a defined order; when in doubt, sort by id. In C++ do not iterate
  `std::unordered_map` or `std::unordered_set` when the order shows: it
  differs between standard libraries.

## 6. Easy to track and trace

### Errors

- Fail loudly at the point of the bug. In C++ use the Godot error macros
  (`ERR_FAIL_COND_V_MSG`, `ERR_FAIL_INDEX_MSG`); in GDScript use
  `push_error` for runtime problems and `assert` for programmer mistakes.
- Never swallow an error silently. If a failure is expected (the TTS server is
  offline), handle it, report it once with `push_warning` or `WARN_PRINT`, and
  keep the app running.
- Error and warning messages (`push_error`, `push_warning`, `assert`,
  `ERR_*_MSG`, `WARN_PRINT`) start with the system name and give the object id
  and the bad value: `Stage: act.bow has negative seconds -3`. The
  structured format below is for event logs, not for these messages.

### Logs

Logs are structured so they can be filtered and diffed. Every line has the
same shape:

```text
[<level>][<system>] <event> key=value key=value
[info][Film] film_written file=film.mp4 seconds=48.2 encoder=windows
```

- **Levels:** `error` (a bug or lost data), `warn` (unexpected but handled),
  `info` (major events: a film opened, written), `debug`
  (developer detail), `trace` (every step). `trace` and `debug`
  are off by default and switched on per system.
- **System** is the system name in `PascalCase`: the folder name for
  GDScript, the `PascalCase` form of the folder name for C++ (`film/` is
  `Film`).
- **Event** is a `snake_case` past-tense name; fields are `key=value` with ids,
  not display names.
- Log through the project's logging helper once it exists; until then, follow
  the same format with `print`/`push_warning`/`push_error` in GDScript and
  `UtilityFunctions::print`/`WARN_PRINT`/`ERR_PRINT` in C++.
- Do not log in per-frame hot paths unless the line is at `trace`
  and behind a check that the level is enabled.
- Never log secrets (API keys, tokens) or personal data.

### Changes

- Commits follow [Conventional Commits](https://www.conventionalcommits.org/)
  with the system as scope: `feat(stage): add a bow`,
  `fix(voice): retry after auth error`.
- A pull request links the issue or design note it implements and lists what
  a reviewer should check by hand.
- Changes a user or tester would notice are recorded in `CHANGELOG.md`
  under `Unreleased`.

## 7. Comments

Comments explain **why**, not **what**. Good names explain what.

- Every public function whose name does not say it all gets a doc comment of
  one to three lines: what it is for, units, and anything surprising (ranges,
  side effects, who owns the result).
- Every public class gets a doc comment that says what it is for and how it
  is used. Keep it under about ten lines, a short usage example included.
  - GDScript: the class doc is a `##` block right after `class_name` and
    `extends`, before any member; a member doc is `##` lines directly above
    the member. Both show in the editor help.
  - C++: `//` above the declaration in the header.
- Inside a function, comment only what the code cannot say: a reason, a
  constraint, a trade-off, a link to the rule or bug it follows.
- Keep comments short. If an explanation inside a function, or on a member,
  needs more than about five lines, it belongs in the system's doc page; link
  to it from the code.
- Write `TODO(<who>): <what> (#<issue>)`. A `TODO` without an issue is not
  allowed on `master`.
- Update or delete a comment in the same change that makes it wrong.

```gdscript
## Seconds performed so far. Never beyond the end, where [signal finished] is
## emitted.
var time: float = 0.0
```

```cpp
// The picture as NV12, the only format every Windows encoder takes. Both sides
// of the frame are even.
PackedByteArray to_nv12(const Ref<Image> &p_image);
```

## 8. Documentation for every change

Documentation is part of the change, not a follow-up. **A pull request that
changes behavior, adds a feature, or changes a public API updates the docs in
the same pull request.** The `Docs` CI check fails a pull request that
changes code without touching `Docs/`, `README.md`, `AGENTS.md` or
`CHANGELOG.md`; see below for the exception.

What to update:

| Change | Update |
| --- | --- |
| New system | Add `Docs/systems/<system>.md` from `Docs/systems/_template.md`, and list it in `Docs/architecture.md` |
| Changed system behavior, API, signals, data schema or log events | That system's `Docs/systems/<system>.md` |
| New folder, autoload, layer or dependency | `Docs/architecture.md` |
| Build, toolchain, export or CI change | `Docs/build.md` (and `README.md` if setup steps change) |
| Anything a user or tester would notice | `CHANGELOG.md` under `Unreleased` |
| New or changed rule | This file and, if agents need it, `AGENTS.md` |
| Anything that can change smoothness, performance or energy | The pull request's Performance section; `Docs/perf_budget.json` when numbers go down |

A system page says what the system is for, its data, its public API and
signals, its log events, how to extend it (add a word, an effect), and how it is
tested. Keep it short and current; a wrong doc is worse than none.

The `CHANGELOG.md` entry is required only for changes a user or tester
would notice; the CI check does not look for it, so reviewers do.

A pull request that truly needs no doc change (a pure refactor, a typo)
starts a line of its description with `[no-docs]` followed by a one-line
reason, for example:

```text
[no-docs] rename a private helper
```

The check then passes. Changes only to `Tests/` or Markdown files never need
it.

## 9. Tests

- Each system has a test script in `Tests/` that runs headless in CI.
- A bug fix comes with a test that fails without the fix, when the bug can be
  reproduced in a test.

## 10. Files and formatting

- Tabs for C++ and GDScript indentation (see `.editorconfig`). UTF-8, LF,
  final newline, no trailing whitespace.
- Group assets by feature. Commit text scenes and resources; track binary
  media with Git LFS. Do not commit the generated `.godot/` folder or exported
  builds.
- Use short-lived feature branches and pull requests into `master`.
- Do not add third-party plugins or addons without approval.

## 11. Smoothness, performance and energy

Every change is reviewed for three things: **smoothness** (no hitch: frame
time and long frames), **performance** (CPU per frame, draw calls,
primitives, redraws, memory, download size) and **energy** (frames drawn
while idle, work while the app is hidden, per-frame work that changes
nothing). The app runs as a web build on iPhones and weak Windows PCs; see
[Performance](systems/performance.md) for how to measure.

- No `queue_redraw()` every frame unless the picture changes that frame.
  Redraw when a value changes, or while an animation runs, and once more
  when it ends.
- Never write an unchanged value to a transform, `modulate` or `visible`
  every frame: any transform write makes the renderer draw a frame, even
  when the value is the same. Compare first.
- Many small shapes of one kind go into one mesh (a triangle array with
  `RenderingServer.canvas_item_add_triangle_array`), not one
  `draw_colored_polygon` or `draw_polyline` each: every such call is its
  own draw call.
- What is heavy to paint and shown more than once is one shared mesh. What
  is painted for a page is let go with it; caches have a limit in bytes.
- Hidden or off-screen nodes are not visible and do not process
  (`visible = false`, `process_mode = PROCESS_MODE_DISABLED`); fading to
  alpha 0 or sliding away is not hiding.
- Anything that animates while nothing plays needs a reason and a
  redraw rate, and redraws on the shared idle ticks (`IdleTicks`), so idle
  screens change on few frames and low processor mode can skip the rest.
- New loops that play by themselves (sounds, timers, JavaScript intervals)
  stop while the app is hidden (`AppLifecycle`).
- Every pull request runs the performance probe (`Tools/perf_probe.gd`,
  headless and rendered) and reports before and after in its Performance
  section. The budget in `Docs/perf_budget.json` is lowered when numbers
  improve and never raised without a written reason.
