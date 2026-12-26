# Side rig

## Purpose

The side-view figure of films. A character is put together from four parts
that know nothing of each other: a body (one per TYPE of character: its
bones, build and way of walking), an outfit, hair, and a weapon with its
moves. Four bodies so far: a grown woman (Liễu Mi), a strong man who
fights with fists or a spear (Thạch Hổ), a slender man, who is a scholar
(Văn An) or a swordsman (Lục Phong) by his clothes and weapon, and a child
(Bé Đậu, Cu Tí, Bé Na), who never fights. A similar character takes a body
and its moves as they are and changes only clothes, hair and colours. The
rig knows nothing about screenplays; [Stage](stage.md) puts it on stage.

## Layer and files

- Layer: presentation. Code: `Scenes/SideRig/`, and the native
  `ShapeCanvas` (`Native/src/shapes/`), which turns outlines into one
  triangle array.
- The parts: `SideBody` and `SideBodies` (measures of each type),
  `SideWeapon` with `SideSword` and `SideSpear` (which clip an action is,
  how arms carry it), `SideDress` with `SideRobeDress`, `SideBrawlerDress`
  and `SideScholarDress` (who paints an outfit), `SideHeads` (whose head),
  `SideCords` (what hangs loose from a look).
- The moves: `SideRig` (joints and the maths), `SidePose` (one pose as a flat
  list of numbers), `SideKeys` (key lists to poses), `SideClips`,
  `SideGestures`, `SideFistClips`, `SideSpearClips` and
  `SideScholarClips` (the clips), `SideChildClips` (a child's, open to all),
  `SideGait`, `SideFighterGait`, `SideScholarGait` and `SideChildGait`
  (walk, run, sprint; a child also skips).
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
  `SideTube` for limbs that bend like cloth, `SideGown` and `SideGrip` for
  fists round a hilt; a child's: `Child/`, measures (`SideChild`), gait and
  clips included, with `SideToys` (stick, pinwheel, a flower drawn on the
  ground) that any body may hold; a spear: `SideSpearPainter`. All draw through
  `SideBrush`; `SideTraces` adds
  ground shade, sword trail and wind.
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
| `CHILD` | `CHILD_COAT` (to the knee, cloth shoes), `CHILD_SHIRT` (short, barefoot) | `BUNS`, `SHORT` (with a flower), `TUFT`, `SHAVED` |

All but the child take every weapon: `NONE`, `SWORD`, `SPEAR`.

A small body scales more than its limbs: `way_scale` how far and high a clip
goes, `hand_scale`, `stature` (shade, head height, camera), `pace` (how fast
it goes on stage). A pose can spread each arm sideways (`oF`, `qF`), and make
a face of its own (`eyes`, `lips`, `brow`), which so far only a child's head
shows; without one the mood of the script shows.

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
4. `adapt` makes the common clips playable with the weapon in hand, and
   `carry` says how the arms carry it when walking and running.
5. Blows say when they land (`on`, `hit` keys) and `SideMoves.LUNGES` how far
   they go, so that `SideMotion.reach` brings them to the target.
6. A body may have its own manner: `SideBody.manners` puts a clip of its own
   in place of one (the woman strikes with the palm, the fighter's fists
   stay up, the slender man bows deeply and laughs behind his sleeve). 
7. `SideBody.is_harmless` is for children: `SideMotion` and `SideCasting` give
   it no weapon, `SideMoves.CALM` a calm clip in place of every fight, and
   `ScreenplayParser` tells the writer when a script arms a child or makes it
   fight.

`Tests/side_combination_test.gd` holds every body with every weapon to this.

The poses, proportions and colours are a port of a drawing the project's
owner approved. `Tests/side_rig_reference.json` holds joints and strands of
that drawing for ten clips; the test compares against them, so change a
number there only when the look itself is to change.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `SideFigure.new(look)` | node | `motion`, `look`, `face`; draws only on `refresh()` |
| `SideMotion.play(id, keeps_facing := true)` | method | Eases into a clip; with `false` it turns to the side first |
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
| Another type (an old man, a fat one) | an entry in `SideBodies` with its measures and gait, a head and a dress, a `Wardrobe` under its body word |

## Tests

`Tests/side_rig_test.gd`: `ShapeCanvas`, joints and strands against the
reference, every clip played after every other without a jump, blows that
reach near and far targets, the sword put away by itself, feet that do not
slide, every outfit in every view as sound triangles of bearable size, and
who is cast.

`Tests/side_combination_test.gd`: the weapon standard for every body with
every weapon (a clip for each action, blows that reach, hands that stay on
the shaft, feet on the ground, no jumps), a thrown spear, every outfit and
hair of every wardrobe, and the words that dress a fighter, a scholar and a swordsman.

`Tests/side_child_test.gd`: the words for children, that none holds a weapon
or strikes, whatever is asked, that their arms rise in front, their pace and
size.

## Performance

A figure is one draw call of 4,000 to 9,000 triangles. Painting costs about
1.6 ms (a child), 2 ms (the woman, the slender man) to 3.6 ms (the bare-chested man) on a desktop core and a
1/30 s step of the motion 0.6 to 0.8 ms, so the stage repaints it 30 times a
second in action and 15 at rest, and the curves are only as fine as the
pixels need.

## Known limits

- Fights, bow and roll are drawn from the side only; standing, walking,
  running and small gestures also from front and back.
- A figure that fades in shows its overlapping pieces.
- Four types so far: old, fat, poor people and other races keep
  the board's figure, and so do men in modern clothes or armour.
- The swordsman fights with the common sword clips; the reference's own
  (one hand, the other in a sword-finger pose, his critical) and the
  scholar's props (book, brush, fan, cup) are not ported.
- A child's butterfly, kite, chalk squares and tree of the reference are not
  ported, nor are hats: a child with a hat keeps the board's figure. Clips
  written for a child look plainer on grown figures, whose faces do not
  follow them.
- The strong man's rock effects of the reference (falling stones, cracked
  ground, the spear's tiger) are not drawn yet; the clips carry them as `fx`,
  which nothing reads. His afterimages are pale like everyone's.
