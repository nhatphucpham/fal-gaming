# Side rig

## Purpose

The side-view figure of films. A character is put together from four parts
that know nothing of each other: a body (one per TYPE of character: its
bones, build and way of walking), an outfit, hair, and a weapon with its
moves. Three bodies so far: a grown woman (Liễu Mi), a strong man who
fights with fists or a spear (Thạch Hổ) and a slender man, who is a scholar
(Văn An) or a swordsman (Lục Phong) by his clothes and weapon. A similar character takes a body
and its moves as they are and changes only clothes, hair and colours. The
rig knows nothing about screenplays; [Stage](stage.md) puts it on stage.

## Layer and files

- Layer: presentation. Code: `Scenes/SideRig/`, and the native
  `ShapeCanvas` (`Native/src/shapes/`), which turns outlines into one
  triangle array.
- The parts: `SideBody` and `SideBodies` (measures of each type),
  `SideWeapon` with `SideSword`, `SideSpear`, `SideCane` and `SideBroom`
  (which clip an action is, how arms carry it), `SideShaft` (what is held
  along a shaft), `SideDress` with `SideRobeDress`, `SideBrawlerDress`,
  `SideScholarDress` and `SideElderDress` (who paints an outfit), `SideHeads` (whose head),
  `SideCords` (what hangs loose from a look).
- The moves: `SideRig` (joints and the maths), `SidePose` (one pose as a flat
  list of numbers), `SideKeys` (key lists to poses), `SideClips`,
  `SideGestures`, `SideFistClips`, `SideSpearClips`,
  `SideScholarClips`, `SideBladeClips` (the swordsman's cuts) and
  `SideStudyClips` with `SideWriting` (reading, writing, tea),
  `SideCaneClips` and `SideLifeClips` (sitting, daily life, old people's
  gestures) (the clips), `SideGait`, `SideFighterGait`, `SideScholarGait`
  and `SideElderGait` (walk, run, sprint).
- One moment: `SideMotion` steps the clip or gait, with `SideArms` (supple
  arms), `SideStrands` (hair, ribbons, coat tails, wide
  sleeves with `SideCuff`), `SideScabbard`, `SideFlight` (a spear in the air), and
  gives a `SideFrame` with every joint solved.
- The picture: `SideFigure` is the node; `SidePainter` hands over to the
  outfit's dress, which goes back to front. The woman's:
  `SideHeadPainter`, `SideFacePainter`, `SideTorsoPainter`,
  `SideArmPainter`, `SideLegPainter`, `SideHipPainter`, `SideClothPainter`
  and `SideGearPainter`; the strong man's: `SideManHead`, `SideManFace`,
  `SideMuscle` and `Brawler/`; the slender man's: `Scholar/`, with
  `SideTube` for limbs that bend like cloth (`firm` in tight sleeves) and
  `SideGown`; every sword and the woman's, slender man's and old couple's
  fists round its hilt: `SideGrip`; the old couple's: `Elder/`; a spear: `SideSpearPainter`, a cane
  or broom: `SideCanePainter`. All draw through
  `SideBrush`; `SideTraces` adds
  ground shade, sword trail and wind.
- Things and effects: `SideProps` (book, fan, brush, cup, sheet in the
  near hand) with `SideHousewares` (leaf fan, incense, betel, needle,
  handkerchief), `SideFurniture` (desk, tea table, stool) and `SideBench`; `Fx/`:
  `SideFxPlayer` starts what the keys ask for, `SideFx` is one effect and
  the table of kinds, painted by `SidePuffFx`, `SideGlintFx`, `SideStoneFx`,
  `SideStoneFist` (both from `SideStone`); `SideInk` keeps the swordsman's
  great blows in the air as brush strokes.
- Who wears what: `SideLook`, `SidePalette`, `SideFace`.

## Data

Rig units: the figure is about 100 tall, looks right, y grows down, the
origin is between the feet. Angles are degrees, 0 down, 90 ahead, 180 up.
Clips count frames at 60 a second; the motion steps at 120 Hz whatever the
frame rate, so a film comes out the same as its preview.

`SideLook` picks each part apart from the others: `body`, `outfit`, `hair`,
`weapon`, `hat`, headband, beard, beads and colours. Which clothes and hair are
drawn for which body is `SideCasting`'s table (`Wardrobe`): a man's cut is
not drawn on a woman's head.

| Body | Outfits | Hair |
| --- | --- | --- |
| `WOMAN` | `ROBE`, `MODERN` (sweater and jeans) | `LONG`, `SHORT`, `BUN` |
| `FIGHTER` | `BARE_CHEST`, `WRAP` (short wrapped coat) | `CROPPED`, `TOPKNOT`, `SHAVED` |
| `SCHOLAR` | `GOWN` (long, wide sleeves), `TUNIC` (to the knees, bracers, boots) | `TOPKNOT`, `HALF_UP`, `PONYTAIL`, `CROPPED`, `SHAVED`; hats `CAP`, `TURBAN` |
| `OLD_MAN` | `ELDER_COAT` (short), `ELDER_LONG_COAT` | `TOPKNOT`, `SHAVED`; hat `TURBAN`; a beard unless told otherwise |
| `OLD_WOMAN` | the same, in her own colours (`SideElderColors`) | `BUN`; hats `KERCHIEF`, `TURBAN` |

All take every weapon: `NONE`, `SWORD`, `SPEAR`, `CANE`, `BROOM`. The old
couple's coats are cut to a `SideElderBody` (hump, thickness of the limbs)
and are worn by those two only.

### The weapon standard

What lets any weapon go with any body:

1. A weapon is a `SideWeapon`: `clips` names a clip for each action of
   `REQUIRED` (attack, combo, critical, block, dodge) and for whatever else
   it does its own way (`act.shoot` throws a spear, `clip.stand` rests with
   it). Actions it does not name are the common clips.
2. Clips are written once, at the clips' size (the woman's). Hands are given
   as places from the shoulder, feet as places on the ground;
   `SideKeys` stretches both by the body's `arm_scale` and `leg_scale` and
   bends elbows and knees to fit. No clip holds a body's own angles.
3. A hand holds a weapon by name or by place along it, never by an angle:
   `"hilt"`, `"scab"`; for a shaft `gF` (from the butt), `span` (to the far
   hand) and `two` (is the far hand on it). When a body cannot reach that
   far, the hand slides along the shaft and does not let go.
   A sword's hilt is as long as the body asks (`hilt_length`, `guard_at`); a
   fist closes round it only when it is there, sheathed or drawn, and until
   then stays a plain hand.
   Held in one hand, forearm and weapon make less than 160 degrees. When a
   clip asks for a straighter line, `SideHaft` drops the palm below the
   forearm, so the haft passes under the arm (`haft_clearance`) and never
   through it; clips need not care. A planted shaft is left alone. A blow looks firmest with the arm
   stretched out and the blade some 12 degrees above the forearm.
4. `adapt` makes the common clips playable with the weapon in hand, and
   `carry` says how the arms carry it when walking and running.
5. Blows say when they land (`on`, `hit` keys) and `SideMoves.LUNGES` how far
   they go, so that `SideMotion.reach` brings them to the target.
6. A body may have its own manner: `SideBody.manners` puts a clip of its own
   in place of one (the woman strikes with the palm, the fighter's fists
   stay up, the slender man bows deeply and laughs behind his sleeve). `SideBody.is_harmless` is for children: no weapon, no blow.

7. A cane or broom can be *planted* (`plant`): its tip stands at `kx`, `ky`
   on the ground and the arm is solved onto it on every frame, so neither
   slips. Out of the arm's reach the tip lifts. `loose` leaves it standing
   alone while the hands are busy. `SideBody.cane` makes it to measure.

`Tests/side_combination_test.gd` holds every body with every weapon to this.

The poses, proportions and colours are a port of a drawing the project's
owner approved. `Tests/side_rig_reference.json` holds joints and strands of
that drawing for ten clips; the test compares against them, so change a
number there only when the look itself is to change.

### Effects and things in hand

A key's `fx` option lists effects as `[kind, x, y, towards, size]`, x from
the body. They start when the key ends (`swing` and `gravity` when it
starts), live as long as `SideFx`'s table says and are painted behind or
before the figure in the same draw call. A clip that gathers strength
(`gravity`) breaks stone with each of its blows. `ink` starts the ink, `burst`
ends it; leaving the clip drops it. An unknown kind is passed over: the
spear critical's tiger (`ho`, `homat`) waits for its painter.

The pose's `prop` puts a thing in the near hand, along the line a blade
would have; `use` opens, tips or turns it. `table` and `set` bring the
furniture, made to the body's measure. A hand key `{"at": point}` is a place on
that furniture, so every body writes on the paper. A figure with a spear
keeps the spear; a cane is put aside.

Other places for a hand: `{"hip": point}`, `{"knee": point}` and
`{"head": point}`, each from that part of the body, whatever its size.
`Table.BENCH` is a bench while `set` goes to 1, and gets a table with a
teapot as it goes on to 2. Gestures of `SideGestures.SEATED` can be made
there (`SideMotion.Posture`).

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `SideFigure.new(look)` | node | `motion`, `look`, `face`; draws only on `refresh()` |
| `SideMotion.play(id, keeps_facing := true, posture := STANDING)` | method | Eases into a clip; with `false` it turns to the side first; `posture`: made on the knees or on a bench |
| `SideMotion.go(gait)` | method | `travel` (rig units) drives the feet, so a standing foot never slides |
| `SideMotion.step(seconds)` | method | The only source of time |
| `SideMotion.reach` | property | Stretches a clip's way ahead so that blows land at any distance |
| `SideMotion.frame.at[SideRig.<joint>]` | property | Where a joint is seen |
| `ShapeCanvas.fill/stroke/push_clip/push_cut/commit` | methods | Shapes with soft edges in one draw call; `tolerance` and `feather` in the caller's units |

## How to extend

| New | Where |
| --- | --- |
| A character of a type there is | nothing: a `SideLook` with its colours, or the traits of a screenplay |
| An outfit | an entry in `SideLook.Outfit`, its colours in `SidePalette`, its painter in `SideDress.get_dress`, its word in a `Wardrobe` |
| Hair | an entry in `SideLook.Hair`, its shape in the head painter, its loose strands in `SideCords`, its word in a `Wardrobe` |
| A hat | an entry in `SideLook.Hat`, its outline in the head painter, its word in `SideCasting.HATS` and a `Wardrobe` |
| A weapon | an entry in `SideLook.Weapon`, a `SideWeapon` with its clips, an entry in `SideWeapon.get_weapon` and in `SideCasting.WEAPONS`, its painter |
| A move | a key list in one of the clip files and, for scripts, an entry in `SideMoves` |
| An effect | a row in `SideFx`'s table and a function that paints it, its name in a key's `fx` |
| A thing to hold | an entry in `SideProps.Held` and its painter, `prop` in a clip |
| A shaft that is no spear | a constant in `SideShaft`, a `SideCane` of its own |
| Another type (a child, a fat man) | an entry in `SideBodies` with its measures and gait, a head and a dress, a `Wardrobe` under its body word |

## Tests

`Tests/side_rig_test.gd`: `ShapeCanvas`, joints and strands against the
reference, every clip played after every other without a jump, blows that
reach near and far targets, the sword put away by itself, feet that do not
slide, every outfit in every view as sound triangles of bearable size, and
who is cast.

`Tests/side_combination_test.gd`: the weapon standard for every body with
every weapon (a clip for each action, blows that reach, hands that stay on
the shaft, feet on the ground, no jumps), a cane that does not slide, a thrown spear, effects that come and end, a brush that stays on the
paper, every outfit and
hair of every wardrobe, and the words that dress a fighter, a scholar, a swordsman and the old. `-- --body=OLD_MAN`
tests one body, `-- --body=NONE` the rest, so they can run side by side.

## Performance

A figure is one draw call of 5,000 to 9,000 triangles. Painting costs about
2 ms (the woman, the slender man) to 3.6 ms (the bare-chested man; the old couple 3.1 to 3.5) on a desktop core and a
1/30 s step of the motion 0.6 to 1.1 ms, so the stage repaints it 30 times a
second in action and 15 at rest, and the curves are only as fine as the
pixels need.

A fighter's critical with its rocks averages 3.4 ms and peaks at 13,300
triangles for a few frames; the swordsman's costs what his other cuts do.

## Known limits

- Fights, bow and roll are drawn from the side only; standing, walking,
  running and small gestures also from front and back.
- A figure that fades in shows its overlapping pieces.
- Four types so far: fat, poor people, children and other races keep
  the board's figure, and so do men in modern clothes or armour.
- Of the swordsman's preview, the dash through bamboo, the leap, and the
  paper background and seal of his critical are not ported.
- The spear critical's tiger is not drawn; it breaks stone like the fists'.
- Writing at the desk is mirrored while the writer faces left; the sheet
  shown at the end always reads right.
- The bench and its table are seen from the side only. An old man's beard is
  long or not there; the old have no modern clothes, armour or bare chest.
- Of the old couple's preview, leaves under the broom and words in the air
  are not ported.
