# Side rig

## Purpose

The side-view figure of films. A character is put together from four parts
that know nothing of each other: a body (one per TYPE of character: its
bones, build and way of walking), an outfit, hair, and a weapon with its
moves. Three bodies so far: a grown woman (Liễu Mi), a strong man who
fights with fists or a spear (Thạch Hổ) and a poor, weak man (Tư Còm). A similar character takes a body
and its moves as they are and changes only clothes, hair and colours. The
rig knows nothing about screenplays; [Stage](stage.md) puts it on stage.

## Layer and files

- Layer: presentation. Code: `Scenes/SideRig/`, and the native
  `ShapeCanvas` (`Native/src/shapes/`), which turns outlines into one
  triangle array.
- The parts: `SideBody` and `SideBodies` (measures of each type),
  `SideWeapon` with `SideSword` and `SideSpear` (which clip an action is,
  how arms carry it), `SideDress` with `SideRobeDress`,
  `SideBrawlerDress` and `SidePauperDress` (who paints an outfit), `SideHeads` (whose head),
  `SideCords` (what hangs loose from a look).
- The moves: `SideRig` (joints and the maths), `SidePose` (one pose as a flat
  list of numbers), `SideKeys` (key lists to poses), `SideClips`,
  `SideGestures`, `SideFistClips`, `SideSpearClips` and `SidePauperClips` (the
  clips), `SideGait`, `SideFighterGait` and `SidePauperGait` (walk, run, sprint).
- One moment: `SideMotion` steps the clip or gait, with `SideArms` (supple
  arms), `SideStrands` (hair, ribbons, coat tails), `SideScabbard`, `SideFlight` (a spear in the air), and
  gives a `SideFrame` with every joint solved.
- The picture: `SideFigure` is the node; `SidePainter` hands over to the
  outfit's dress, which goes back to front. The woman's:
  `SideHeadPainter`, `SideFacePainter`, `SideTorsoPainter`,
  `SideArmPainter`, `SideLegPainter`, `SideHipPainter`, `SideClothPainter`
  and `SideGearPainter`; the strong man's: `SideManHead`, `SideManFace`,
  `SideMuscle` and `Brawler/`; the poor man's: all of `Pauper/`; a spear:
  `SideSpearPainter`; a bowl or a bun in the hand: `SideHeldPainter`. All draw through
  `SideBrush`; `SideTraces` adds
  ground shade, sword trail and wind.
- Who wears what: `SideLook`, `SidePalette`, `SideFace`.

## Data

Rig units: the figure is about 100 tall, looks right, y grows down, the
origin is between the feet. Angles are degrees, 0 down, 90 ahead, 180 up.
Clips count frames at 60 a second; the motion steps at 120 Hz whatever the
frame rate, so a film comes out the same as its preview.

`SideLook` picks each part apart from the others: `body`, `outfit`, `hair`,
`weapon`, headband, beard, beads and colours. Which clothes and hair are
drawn for which body is `SideCasting`'s table (`Wardrobe`): a man's cut is
not drawn on a woman's head.

| Body | Outfits | Hair |
| --- | --- | --- |
| `WOMAN` | `ROBE`, `MODERN` (sweater and jeans) | `LONG`, `SHORT`, `BUN` |
| `FIGHTER` | `BARE_CHEST`, `WRAP` (short wrapped coat) | `CROPPED`, `TOPKNOT`, `SHAVED` |
| `PAUPER` | `RAGS` (torn and patched), `HOMESPUN` (the same clothes whole) | `TOPKNOT`, `CROPPED`, `LONG`, `SHAVED` |

All take every weapon: `NONE`, `SWORD`, `SPEAR`.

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
   stay up). `stoop` bends its chest further than every clip says, and `pace`
   makes it slower on its way. `SideBody.is_harmless` is for children: no weapon, no blow.

Everyday clips (`SidePauperClips`: hunger, cough, cold, begging, eating,
sitting, pleading, fainting, thanks) are for every body too. Two pose fields
serve them: `shake`, how hard one shivers, and `prop`, what the near hand
holds.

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
| A weapon | an entry in `SideLook.Weapon`, a `SideWeapon` with its clips, an entry in `SideWeapon.get_weapon` and in `SideCasting.WEAPONS`, its painter |
| A move | a key list in one of the clip files and, for scripts, an entry in `SideMoves` |
| Another type (a child, an old man) | an entry in `SideBodies` with its measures and gait, a head and a dress, a `Wardrobe` under its body word |

## Tests

`Tests/side_rig_test.gd`: `ShapeCanvas`, joints and strands against the
reference, every clip played after every other without a jump, blows that
reach near and far targets, the sword put away by itself, feet that do not
slide, every outfit in every view as sound triangles of bearable size, and
who is cast.

`Tests/side_combination_test.gd`: the weapon standard for every body with
every weapon (a clip for each action, blows that reach, hands that stay on
the shaft, feet on the ground, no jumps), a thrown spear, every outfit and
hair of every wardrobe, the words that dress a fighter or
a poor man, and what the poor man holds and rests in.

## Performance

A figure is one draw call of 5,000 to 9,000 triangles. Painting costs about
2 ms (the woman) to 3.3 ms (the bare-chested man) on a desktop core and a
1/30 s step of the motion 0.6 to 0.8 ms, so the stage repaints it 30 times a
second in action and 15 at rest, and the curves are only as fine as the
pixels need.

## Known limits

- Fights, bow and roll are drawn from the side only; standing, walking,
  running and small gestures also from front and back.
- A figure that fades in shows its overlapping pieces.
- Three types so far: other men, children and other races keep the board's
  figure.
- The strong man's rock effects of the reference (falling stones, cracked
  ground, the spear's tiger) are not drawn yet; the clips carry them as `fx`,
  which nothing reads. His afterimages are pale like everyone's.
- The poor man of the reference also carries a sack of rice; that needs
  things that lie on the stage, which there are none of yet. Only his own
  clothes are drawn for him: the woman's robe would give him her waist.
