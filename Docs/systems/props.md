# Props

## Purpose

The store of things a film can put on its stage or into a character's hands:
instruments, bowls, papers, an altar, footprints. A prop is drawn once and any
film may use it. It knows how a thing looks and where it is, not why: a
screenplay's `Đạo cụ:` lines say that (see [Screenplay](screenplay.md)).

A character's weapon is not a prop: it belongs to the
[side rig](side_rig.md) and its moves.

## Layer and files

- Layer: presentation, `Scenes/Props/`.
- `PropCatalog`: the registry, one row per prop. `PropInstruments`,
  `PropHousewares`, `PropMeal`, `PropPapers`, `PropYard` and `PropClimb` draw them with a
  `SideBrush`; the table, stool and dishes of `PropMeal` are those of the side
  rig (`SideBoard`, `SideMeal`), drawn there once;
  `PropLook` is what a drawing may differ in (colour, time, whether it is seen
  from above).
- `PropPiece`: one prop on the stage, standing, held or on its way from one to
  the other. `PropGlow`: the light of a lamp. `PropKeeper`: all pieces of the
  scene, behind and in front of the characters.
- `PropPack`, `PropPackReader`, `PropPackShelf`: props that come as files, see
  [Props from files](prop_packs.md).
- `Scenes/SideRig/side_carried.gd` (`SideCarried`): the prop a figure holds;
  bends its arms round it and paints it between them.
- Depends on: [Side rig](side_rig.md), [Stage](stage.md) (`StageLens`,
  `StageActor`).

## Behaviour

- Put: a prop named without `thêm` moves the nearest one of its kind, gliding
  for `PropKeeper.GLIDE_SEC`; the first time it is simply there. Put before
  anything else in a scene, it is there from the first frame.
- Held: `hold.hand` in one hand, `hold.hug` in the arms, `hold.back` over the
  shoulder. The hand that has a weapon keeps it, the prop goes to the other
  one; during a gesture the far arm keeps what is hugged. One prop per
  character: a new one takes the old one's place. While that hand has a book
  or a bowl of the rig's own ("đọc sách", "ăn cơm"), the prop is out of sight.
- Opened and shut (`way.open`, `way.shut`): over its row's `open_seconds`, at
  once when the scene begins so. Only props from files open so far.
- On another prop: at the height of its row's `top`.
- Order: scenery, then what lies flat, then the rest, all behind the cast;
  what is changing hands is in front.
- From above (`angle.high`, `angle.top`) flat things show their whole face.
  Along the road (`angle.front`, `angle.behind`) scenery is left out.
- Climbed: a row with `climbed(kind, from, to, height)` can be got on, over or
  into (`StageClimbs`); the three numbers are its edge, in rig units, and the
  hands and feet keep to them.
- Everything goes when the scene changes.
- Time is the stage's, so a film shows the same flame in every run.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `PropCatalog.get_row(id) -> Row` | static method | `size`, `hold_id` ("" when it cannot be held), `top`, `is_flat`, `is_set`, glow |
| `PropKeeper.show_cue(cue, target, origin_x, is_there)` | method | Does what a `PROP` cue says |
| `PropKeeper.advance(delta, now)`, `follow(lens)`, `clear()` | methods | Each step, each camera move, each scene |
| `PropKeeper.get_view(id, lens) -> Rect2` | method | Where the prop last touched is seen, for a close-up |
| `StagePuppet.carry(carried)` | method | Null for nothing |

## How to extend

A prop that the app need not ship is a file, no code: see
[Props from files](prop_packs.md).

A prop needed by one film goes into this store, not into that film:

1. A `static func paint_<name>(brush, look)` in the file it fits, in rig
   units: the middle of what it stands on is (0, 0), up is negative, a person
   is 100 tall. Put every outline through `look.lay` when it lies flat.
2. A row in `PropCatalog`: how it is drawn, its size, and `carried(...)` with
   the grip, `flat()`, `scenery(top)`, `climbed(...)` or `lit(...)` when they apply.
3. Its words in `props` of `Data/Screenplay/vocabulary.tres`. The parser, the
   form, the library's shelf, JSON and the agents' guide then know it.
4. A look at it on the stage from the side and from above, held if it can be.

## Tests

`Tests/prop_test.gd`: every row has a word and a drawing, and
putting, handing over, taking away, scene changes and close-ups.
`Tests/screenplay_draft_test.gd` writes and reads every word in every hold.

## Known limits

- Animals and riders hold nothing.
- A character holds one prop at a time.
- Nobody sits down on a prop but a statue they climb: "ngồi vào bàn" and "ăn cơm" bring their own
  table and stool, so a film needs no `bàn ăn` there.
- A prop does nothing by itself: a vase that breaks is a vase taken away and
  shards put down.
- Props are not dragged on the stage in the studio; their place is a field of
  the form.
