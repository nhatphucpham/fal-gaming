# Props from files

## Purpose

A prop as one file, `<name>.falasset`, that the user drops onto the studio: its
drawings from every side, its size, how it is held and how it moves. No new
build of the app is needed. Whoever draws it makes the file; the user looks at
it on one page and keeps it or says what should change.

## Layer and files

- Layer: presentation, `Scenes/Props/` and `Scenes/Studio/`.
- `PropPack`: the data and its painting. `PropPackReader`: reads the file and
  tells what is wrong with it, in Vietnamese. `PropPackShelf`: those kept in
  `user://props`, put into `PropCatalog`, `SideHold` and the script's words when
  the app starts.
- `AssetFiles`: sorts what is dropped or chosen into props and sounds, out of
  zip files too. `StudioScreen.take_files()` hands them on.
- `PackDesk`: where the props come in. `PackSheet`: the page to look at one, of
  `PackCell`s. `PackBatchSheet`: the page for several. `PackListSheet`: those
  kept, and the way to bring others; "Thêm đồ vật" on the library's tab "Đồ vật" opens it.
- Depends on: [Props](props.md), [Side rig](side_rig.md), [Studio](studio.md).

## Behaviour

- A file with any problem is refused whole. An id or a name that belongs to
  another prop, or a name that is a word of the `Đạo cụ:` line, is a problem.
- While it is looked at, the store has it but scripts do not know its name.
- Kept again under the same id, it replaces the one before, whose file stays
  as `<name>.old`; so does the file of one that is taken out.
- One file alone opens `PackSheet`; several, or a zip file with several, open
  `PackBatchSheet`: a picture of each, new or in the place of which, and what is
  wrong. "Chốt cả N món" keeps all that can be; the others stay with the reason.
  It reads one file each frame. It does not try the hands; "Xem" does.
- In a zip file, props and sounds are found in every folder; other files are left
  alone. Its limits are 1000 files and 1 GB unpacked, its sounds wait in
  `user://unpacked` until the page for sounds closes. A zip file within a zip file
  is not opened.
- **After an update of the app** all of them are still there: the installer
  never touches `user://`. If the new version has a prop of its own under the
  same id or name, the user's goes before it (`_covered` holds the app's own until
  the user's is taken out). A file the new version cannot use stays on the
  disk, and `PackListSheet` says why (`PropPackShelf.left_out`).
- `PackSheet` marks in red whose hands do not reach the grips.
- `Tools/export_film.gd` and `Tools/agent_bridge.gd` load the kept ones too.
- Files are data: nothing in them is run, and sizes and counts have limits.

## The file

JSON in UTF-8. Units are the rig's: a person is 100 tall, (0, 0) is the middle of
what it stands on, up is negative.

| Field | Meaning |
| --- | --- |
| `format` | 1 |
| `id` | `prop.<small letters, digits, _>`; the same id replaces |
| `names` | What scripts call it; the first is shown |
| `size` | `[width, height]` |
| `top` | How high what is put on it stands; its height if left out |
| `color`, `colors` | The main colour, and others that suit it |
| `open_seconds` | How long it takes to open; left out if it does not |
| `glow` | `{"color", "at", "radius"}` for a lamp |
| `views` | `side` always; `quarter`, `front`, `behind`, `above`, or `side` stands in |
| `held`, `held_above` | Drawings by how far the holder is turned to us, in degrees (-90 from behind, 0 from the side, 90 from the front), `held_above` seen from 45 degrees up; the nearest is taken |
| `hold` | How it is held; left out for what nobody carries |

A view is `{"frames": [...], "over": [...]}`: frames from shut to open, and what
lies over the holding hand. A frame is a list of strokes, each with `points`
as `[x, y, x, y, ...]`:

| Stroke | Meaning |
| --- | --- |
| `{"fill": colour}` | A filled shape |
| `{"gradient": [colours], "offsets", "from", "to"}` | The same, shaded |
| `{"line": colour, "width", "closed"}` | A line |
| `{"ink": width}` | The dark outline, behind the shape |
| `{"clip": 1}` ... `{"unclip": 1}` | Only what is inside shows |
| `{"swing": [strokes], "at", "degrees", "seconds"}` | To and fro by itself, all the time |
| `{"spin": [strokes], "at", "seconds"}` | Round and round |

A colour is `#rrggbb`, `#rrggbbaa`, or `main`, `main-0.3` (darker), `main+0.2`
(lighter): those follow a script's `màu`.

`hold` is `{"with": "hand" or "arms", "grip": [x, y], "anybody": {"carried",
"used"}}`, and `child` and `stout` beside `anybody` where those need another.
Each of the two is a `SideHold`: `at` before the chest, `near` and `far` hands
with `kind` (`flat`, `cup`, `fist`, `pinch`, `hook`), `at`, `fingers`, `palm`,
`gap`, `elbow`, and `hanging` or `over_arms`.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `PropPackReader.read(text)` | static method | `pack`, or null and `problems` |
| `PropPackShelf.load_all()` | static method | At the start of the app |
| `PropPackShelf.show(pack)`, `let_go()` | static methods | For a look only |
| `PropPackShelf.keep(pack)`, `remove(id)` | static methods | False when the disk refuses |
| `PropPackShelf.left_out` | static property | Files kept but not usable, and why |
| `AssetFiles.gather(paths)` | static method | `props`, `sounds`, `problems` |
| `SideFrame.get_hold_miss()` | method | How far hands are from their grips |

## Tests

`Tests/prop_pack_test.gd`; `Tools/Installer/test_installer.ps1` checks on Windows
that the user's files outlive an update.

## Known limits

- Not in the browser and not on phones.
- Three ways to move: opening, swinging, spinning.
- A film that uses such a prop needs its file on every computer it is opened on.
- A hand that also has a weapon holds by `grip` alone.
