# Agent instructions

Read `Docs/conventions.md` before changing code and follow it. It is the
project's coding standard; the points below are the ones most often missed.

- **Layers.** Reading, planning and exporting films lives in `Systems/`
  (GDScript) and `Native/` (C++ where speed asks for it); scenes handle
  presentation and input. The studio changes a film only by writing its
  script; the stage only performs one.
- **Data first.** Words of a script, characters, sounds and skill looks are
  `Resource` data under `Data/`, with stable ids like `act.bow`. Do not add
  `match`/`switch` branches per content type; use a registry.
- **Repeatable.** A script gives the same film every time: what moves on the
  stage follows the stage's clock (`StageView.advance()`), never the wall
  clock, a `Tween` or unseeded chance.
- **Traceable.** Fail loudly with Godot error macros, `push_error` or
  `assert`; messages start with the system name (`Stage: ...`). Event logs
  use `[<level>][<System>] <event> key=value`. Never log secrets.
- **Clear.** Follow the naming table. GDScript is statically typed. Comments
  say why; function doc comments are one to three lines, class doc comments
  under about ten; no commented-out code; every `TODO` has an issue.
- **Docs in the same PR.** Every change in behavior, API, data schema, build
  or architecture updates the matching doc (`Docs/systems/<system>.md` from
  `Docs/systems/_template.md`, `Docs/architecture.md`, `Docs/build.md`).
  Changes a user or tester would notice also get a `CHANGELOG.md` entry.
  The `Docs` CI check fails code changes that touch no docs; a line starting
  with `[no-docs] <reason>` in the PR description is only for pure refactors
  and typos.
- Fill in the pull request template checklist. One concern per PR, Conventional
  Commits with the system as scope (`feat(stage): ...`).
- **Smoothness, performance, energy.** Review every change for all three
  (`Docs/conventions.md`, section 11): redraw only when the picture
  changes, never write unchanged transforms every frame, batch small
  shapes into one mesh, hide and stop what is off screen, put idle
  animation on `IdleTicks`, stop loops while the app is hidden, and report
  `Tools/perf_probe.gd` before and after in the pull request.
- Keep the app light: GL Compatibility renderer, modest assets, and nothing
  that assumes a desktop-only GPU or input device. Do not add third-party
  plugins or addons without approval.
- Validate with the import and smoke test commands in the README before
  opening a PR, and report any inability to validate. If you change native
  code, also build the extension.
- Do not commit the generated `.godot/` folder or exported builds.
