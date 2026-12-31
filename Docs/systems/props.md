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
  `PropHousewares`, `PropMeal`, `PropPapers`, `PropYard`, `PropDoor` and `PropClimb` draw them with a
  `SideBrush`; the table, stool and dishes of `PropMeal` are those of the side
  rig (`SideBoard`, `SideMeal`), drawn there once;
  `PropLook` is what a drawing may differ in (colour, time, whether it is seen
  from above).
- `PropPiece`: one prop on the stage, standing, held or on its way from one to
  the other. `PropGlow`: the light of a lamp. `PropKeeper`: all pieces of the
  scene, behind and in front of the characters.
- `PropSeating`: who sits at which table or stool of the scene; the figure
  paints the table and what is on it over itself.
- `PropEye`: the perspective of a solid prop looked at along the stage;
  `PropAlong` draws scenery from there (altar, door, wall, statues, cellar).
- `PropPack`, `PropPackReader`, `PropPackShelf`: props that come as files, see
  [Props from files](prop_packs.md).
- `Scenes/SideRig/side_carried.gd` (`SideCarried`): the prop a figure holds;
  bends its arms round it and paints it between them. `SideHold` is the table
  of holds, `SideHeld` solves one in space, `SidePropHand` paints the hands.
- Depends on: [Side rig](side_rig.md), [Stage](stage.md) (`StageLens`,
  `StageActor`).

## Behaviour

- Put: a prop named without `thêm` moves the nearest one of its kind, gliding
  for `PropKeeper.GLIDE_SEC`; the first time it is simply there. Put before
  anything else in a scene, it is there from the first frame.
- What changes from the back to the arms of the same person does not glide, and
  who has their back to us takes things on the side we do not see.
- Held: `hold.hand` in one hand, `hold.hug` in the arms, `hold.back` over the
  shoulder. The hand that has a weapon keeps it, the prop goes to the other
  one, and so it does while the near hand tells something (points, wipes
  tears); what is hugged stays with the far arm then. Who only nods, sits
  down or is hit holds on with both hands (`SideCarried.HOLD_ON`). One prop per
  character: a new one takes the old one's place. While that hand has a book
  or a bowl of the rig's own ("đọc sách", "ăn cơm"), the prop is out of sight.
- Each prop has its own hold (`SideHold`): where it is before the body, how it
  lies and what every hand does, once as it is carried and once as it is used.
  It is solved in space, so it keeps one true angle from every side and from
  above. It comes so near that both hands reach their places on it
  (`SideHeld.come_within_reach`); children and stout people have holds of
  their own for what does not suit them.
- What lies on the forearms (`SideHold.on_arms`) is drawn over them from the
  front; from above only over the arms that are under it
  (`SideHeld.is_over`). What is grasped, like a lute's body, is under them.
- A thing in one fist is held near its middle and points up as much as ahead:
  held level it would lie across the chest for who sees it from the front.
- Who falls, faints, collapses or trips (`SideCarried.LET_GO`) loses it: it
  falls to the ground, lies there while they do and is picked up after.
- With a weapon or a cane in the near hand the far one takes the prop, in a
  hold of its own where the usual one needs both (`SideHold._make_spare`); it
  goes over in a third of a second.
- Used: `dùng`, `đưa ra`, `dâng`, `giơ` or `gảy` with who has it holds it out,
  plays it or holds it up (`ScreenplayCue.USE_PROP`), `thu về` or `hạ` carries
  it again (`REST_PROP`). Who does not have it yet gets it first.
- Opened and shut (`way.open`, `way.shut`): over its row's `open_seconds`, at
  once when the scene begins so. The locked door (its bar comes off first), the
  torn leaf and props from files do; the others have no drawing for it, and the
  parser says so.
- On another prop: at the height of its row's `top`, and never over its edge.
- Sat at: see [Stage](stage.md), "Sitting down". A table in use is painted by
  whoever sits there, between the body and the near arm, together with what is
  on it (`PropPiece.is_covered`); two at one table paint a half each. It is
  painted again only when something on it has changed.
- Order: scenery, then what lies flat, then the rest, all behind the cast;
  what is changing hands is in front.
- From above (`angle.high`, `angle.top`) flat things show their whole face.
- Along the stage (`angle.front`, `angle.behind`) every piece stands among the
  cast, the nearer over the farther (`PropKeeper._sort_by_depth`). Scenery
  stands beside the way (`PropPiece.get_aside`), a stool where its sitter is.
  Rows that are `solid()` are drawn anew for the eye there; `across()` is
  scenery that crosses the way, like a wall. A close shot leaves out what is
  nearer than whom it is about.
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
| `PropKeeper.advance(delta, now)`, `follow(shots, troupe)`, `clear()` | methods | Each step, each camera move, each scene |
| `PropKeeper.get_view(id, lens) -> Rect2` | method | Where the prop last touched is seen, for a close-up |
| `StagePuppet.carry(carried)` | method | Null for nothing |
| `SideCarried.use_goal` | property | 1 to use it, 0 to carry it |
| `SideHold.get_hold(id, which, build, is_spare)` | static method | One hold of the table |

## How to extend

A prop that the app need not ship is a file, no code: see
[Props from files](prop_packs.md).

A prop needed by one film goes into this store, not into that film:

1. A `static func paint_<name>(brush, look)` in the file it fits, in rig
   units: the middle of what it stands on is (0, 0), up is negative, a person
   is 100 tall. Put every outline through `look.lay` when it lies flat.
2. A row in `PropCatalog`: how it is drawn, its size, and `carried(...)` with
   the grip, `flat()`, `solid()`, `scenery(top)`, `across()`, `climbed(...)` or `lit(...)` when they apply;
   `opens(seconds)` when the painter heeds `look.opening`, then also in the agents' guide.
3. Its words in `props` of `Data/Screenplay/vocabulary.tres`. The parser, the
   form, the library's shelf, JSON and the agents' guide then know it.
4. If it can be held, its two holds in `SideHold._make`: think first how a
   person holds the real thing. Two hands: also one for one hand in
   `_make_spare`. Its painter gets `look.tilt` when it is looked down on and
   `look.ways` when it lies aslant; a box says how large it is (`sized`).
   A `solid()` one gets `look.eye` when the camera looks along the stage.
5. A look at it on the stage from the side, from the front, from behind and from above, standing there and held
   if it can be, by a slender figure, a wide-sleeved one, a stout one and a child.

## Tests

`Tests/prop_test.gd`: every row has a word and a drawing, and
putting, handing over, using, taking away, scene changes and close-ups, and
that the hands of a hold are on the prop, with and without a weapon.
`Tests/seating_test.gd`: one table and one stool each however often somebody
sits down, what lies on the table, and the order seen along the stage.
`Tests/screenplay_draft_test.gd` writes and reads every word in every hold.

## Known limits

- Animals and riders hold nothing.
- A character holds one prop at a time.
- People sit down on a stool, at a table and on a statue they climb, on
  nothing else.
- A dish, a sheet or a pot laid out at a table lies over what is in the middle
  of it already.
- A prop does nothing by itself: a vase that breaks is a vase taken away and
  shards put down.
- Props are not dragged on the stage in the studio; their place is a field of
  the form.
