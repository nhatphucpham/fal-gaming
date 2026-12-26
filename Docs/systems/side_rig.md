# Side rig

## Purpose

The side-view figure of films: one skeleton with its moves for one TYPE of
character, so far a grown woman with a sword (Liễu Mi is the first). A
similar character takes the skeleton and the moves as they are and changes
only clothes, hair and colours. It knows nothing about screenplays;
[Stage](stage.md) puts it on stage.

## Layer and files

- Layer: presentation. Code: `Scenes/SideRig/`, and the native
  `ShapeCanvas` (`Native/src/shapes/`), which turns outlines into one
  triangle array.
- The moves: `SideRig` (bones and measures), `SidePose` (one pose as a flat
  list of numbers), `SideKeys` (key lists to poses), `SideClips` and
  `SideGestures` (the clips), `SideGait` (walk, run, sprint).
- One moment: `SideMotion` steps the clip or gait, with `SideArms` (supple
  arms), `SideStrands` (hair, ribbons, coat tails), `SideScabbard`, and
  gives a `SideFrame` with every joint solved.
- The picture: `SideFigure` is the node; `SidePainter` goes back to front
  through `SideHeadPainter`, `SideFacePainter`, `SideTorsoPainter`,
  `SideArmPainter`, `SideLegPainter`, `SideHipPainter`, `SideClothPainter`
  and `SideGearPainter`, which draw through `SideBrush`; `SideTraces` adds
  ground shade, sword trail and wind.
- Who wears what: `SideLook`, `SidePalette`, `SideFace`.

## Data

Rig units: the figure is about 100 tall, looks right, y grows down, the
origin is between the feet. Angles are degrees, 0 down, 90 ahead, 180 up.
Clips count frames at 60 a second; the motion steps at 120 Hz whatever the
frame rate, so a film comes out the same as its preview.

`SideLook` picks each part apart from the others: outfit (`ROBE`,
`MODERN`: sweater and jeans), hair (`LONG`, `SHORT`, `BUN`), weapon (`NONE`,
`SWORD`) and colours.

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
| A character of this type | nothing: a `SideLook` with its colours, or the traits of a screenplay |
| An outfit or hair | an entry in `SideLook`, its shapes in the torso, arm, leg or head painter |
| A move | a key list in `SideGestures` (or `SideClips`) and, for scripts, an entry in `SideMoves` |
| Another type (a man, a child, an old man) | its own skeleton and clips; `SideCasting` decides who gets which |

Hands hold things by where they are held: name a place (`"hilt"`, `"scab"`)
in a key rather than an angle for the blade.

## Tests

`Tests/side_rig_test.gd`: `ShapeCanvas`, joints and strands against the
reference, every clip played after every other without a jump, blows that
reach near and far targets, the sword put away by itself, feet that do not
slide, every outfit in every view as sound triangles of bearable size, and
who is cast.

## Performance

A figure is one draw call of 7,000 to 9,000 triangles. Painting costs about
2.5 to 3 ms on a desktop core and a 1/30 s step of the motion 0.75 ms, so
the stage repaints it 30 times a second in action and 15 at rest, and the
curves are only as fine as the pixels need.

## Known limits

- Fights, bow and roll are drawn from the side only; standing, walking,
  running and small gestures also from front and back.
- A figure that fades in shows its overlapping pieces.
- One type so far: men, children and other races keep the board's figure.
