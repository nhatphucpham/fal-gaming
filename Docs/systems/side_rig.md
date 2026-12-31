# Side rig

## Purpose

The side-view figure of films. A character is put together from four parts
that know nothing of each other: a body (one per TYPE of character: its
bones, build and way of walking), an outfit, hair, and a weapon with its
moves. Four bodies so far: a grown woman (Liễu Mi), a strong man who
fights with fists or a spear (Thạch Hổ), a slender man, who is a scholar
(Văn An) or a swordsman (Lục Phong) by his clothes and weapon, a child
(Bé Đậu, Cu Tí, Bé Na), who never fights, a stout man (Bác Thịnh), an
innkeeper, a rich man or a monk by his clothes, and a poor, weak man (Tư
Còm). A similar character takes a body
and its moves as they are and changes only clothes, hair and colours. The
rig knows nothing about screenplays; [Stage](stage.md) puts it on stage.

## Layer and files

- Layer: presentation. Code: `Scenes/SideRig/`, and the native
  `ShapeCanvas` (`Native/src/shapes/`), which turns outlines into one
  triangle array.
- The parts: `SideBody` and `SideBodies` (measures of each type),
  `SideWeapon` with `SideSword`, `SideSpear`, `SideShield`, `SideCane`, `SideBroom`,
  `SideStaff` and `SideRod` (`SideTorch`, `SideWand`)
  (which clip an action is, how arms carry it), `SideShaft` (what is held
  along a shaft), `SideDress` with `SideRobeDress`, `SideBrawlerDress`,
  `SideScholarDress`, `SideStoutDress`, `SidePauperDress` and `SideElderDress` (who paints an outfit), `SideHeads` (whose head),
  `SideCords` (what hangs loose from a look).
- The moves: `SideRig` (joints and the maths), `SidePose` (one pose as a flat
  list of numbers), `SideKeys` (key lists to poses), `SideClips`,
  `SideGestures`, `SideFistClips`, `SideSpearClips`, `SideScholarClips`,
  `SideBladeClips` (the swordsman's cuts), `SideRangedClips` (shots with a bow),
  `SideTorchClips`, `SideWandClips`, `SideStaffClips`,
  `SideShieldClips` (sword or spear beside a shield), `SideStudyClips` with
  `SideWriting` (writing, tea), `SideRestClips` (reading, a table to sit at,
  a meal, both knees), `SideClimbClips` (up, over, into a cellar, onto a
  horse), `SideChildClips` (a child's, open
  to all), `SideStoutClips`, `SidePauperClips`, `SideCaneClips` and
  `SideLifeClips` (sitting, daily life, old people's gestures) (the clips), `SideGait`, `SideFighterGait`,
  `SideScholarGait`, `SideChildGait`, `SideStoutGait`, `SidePauperGait` and `SideElderGait` (walk, run, sprint;
  a child also skips).
- One moment: `SideMotion` steps the clip or gait, with `SideArms` (supple
  arms), `SideStrands` (hair, ribbons, coat tails, wide
  sleeves with `SideCuff`), `SideScabbard`, `SideCross` (the sword arm at the
  scabbard), `SideFlight` (a spear in the air),
  `SideBelly` (a heavy belly on springs), and
  gives a `SideFrame` with every joint solved.
- The picture: `SideFigure` is the node; `SidePainter` hands over to the
  outfit's dress, which goes back to front. Every head and neck is in
  `Head/`, see below. The woman's body:
  `SideTorsoPainter`, `SideArmPainter`, `SideLegPainter`, `SideHipPainter`,
  `SideClothPainter`, `SideSkirt` (one closed cloth round both legs, for
  every robe, girl's coat and old woman's coat)
  and `SideGearPainter`; the strong man's:
  `SideMuscle` and `Brawler/`; the slender man's: `Scholar/`, with
  `SideTube` for limbs that bend like cloth (`firm` in
  tight sleeves) and `SideGown`; the stout man's:
  `Stout/`, where everything on the trunk lies on `SideStoutShape`, round
  cross sections that are right from any side; a child's: `Child/`, measures
  (`SideChild`), gait and clips included; the poor
  man's: `Pauper/`; the old couple's: `Elder/`; every sword and the fists
  round its hilt, except the strong man's: `SideGrip`; a spear:
  `SideSpearPainter`, a cane or broom: `SideCanePainter`; a
  torch, wand or staff: `SideRodPainter`, with `SideLight` (flame, glow, a
  mage's dome) stepped by `SideFlame`; a shield:
  `SideShieldShape` (a dish in space) and `SideShieldPainter`, with
  `SideCouchPainter` for the hand on a level spear beside it. All draw through
  `SideBrush`; `SideTraces` adds
  ground shade, sword trail and wind.
- Things and effects: `SideProps` (fan, brush, cup, sheet in the
  near hand; the book and the letter that are read by `SideReading`; rice,
  chopsticks and dishes by `SideMeal`; the stick and pinwheel of `SideToys`, which also draws a flower
  on the ground; bowl and bun by
  `SideFood`; leaf fan, incense, betel, needle and handkerchief by
  `SideHousewares`) with `SideFurniture` (desk, tea table, stool),
  `SideBoard` (the table to sit at, turned with the view) and `SideBench`; `Fx/`:
  `SideFxPlayer` starts what the keys ask for, `SideFx` is one effect and
  the table of kinds, painted by `SidePuffFx`, `SideGlintFx`, `SideStoneFx`,
  `SideStoneFist` (both from `SideStone`), `SideMagicFx` (flash, gathering
  light, trace, circle on the ground); `SideInk` keeps the swordsman's
  great blows in the air as brush strokes, and `SideSwordFx` has what they
  stir up: wind, ink on the blade, shards, the ground giving way.
- Only for a leading part: `SideFineFace` and `SideFineFeatures` (his face),
  `SideHairComb` (strands), `SideFineHand`, `SideNeckRing` (collars),
  `SideSplitGown` (two flaps), `SideSeated` (cloth on a seat).
- Who wears what: `SideLook`, `SidePalette`, `SideFace`.

## Data

Rig units: the figure is about 100 tall, looks right, y grows down, the
origin is between the feet. Angles are degrees, 0 down, 90 ahead, 180 up.
Clips count frames at 60 a second; the motion steps at 120 Hz whatever the
frame rate, so a film comes out the same as its preview.

`SideLook` picks each part apart from the others: `body`, `outfit`, `hair`,
`race`, `weapon`, `hat`, headband, beard, beads, armour and colours. Which
clothes and hair are drawn for which body is `SideWardrobe`'s table; for a
word it has nothing for, a body wears its usual. Any hat goes on any head
(`SideHat`; the rich man's cap and an old man's turban are cut for theirs),
a headband too (`SideHeadband`).

| Body | Outfits | Hair |
| --- | --- | --- |
| `WOMAN` | `ROBE`, `MODERN` (sweater and jeans) | `LONG`, `SHORT`, `BUN`, `SHAVED` |
| `FIGHTER` | `BARE_CHEST`, `WRAP` (short wrapped coat) | `CROPPED`, `TOPKNOT`, `SHAVED` |
| `SCHOLAR` | `GOWN` (long, wide sleeves), `TUNIC` (to the knees, bracers, boots), `MODERN` | `TOPKNOT`, `HALF_UP`, `PONYTAIL`, `CROPPED`, `SHAVED`; `CAP` when he is called a scholar |
| `CHILD` | `CHILD_COAT` (to the knee, cloth shoes), `CHILD_SHIRT` (short, barefoot) | `BUNS`, `SHORT` (with a flower), `TUFT`, `SHAVED` |
| `STOUT` | `APRON`, `PLAIN_COAT`, `SILK` (jade pendant, embroidered back), `KASAYA` (a monk's robe) | `TOPKNOT`, `CROPPED`, `SHAVED`; the headband is a headcloth |
| `PAUPER` | `RAGS` (torn and patched), `HOMESPUN` (the same clothes whole), `GOWN`, `TUNIC` | `TOPKNOT`, `CROPPED`, `LONG`, `SHAVED` |
| `OLD_MAN` | `ELDER_COAT` (short), `ELDER_LONG_COAT` | `TOPKNOT`, `SHAVED`; a beard unless told otherwise |
| `OLD_WOMAN` | the same, in her own colours (`SideElderColors`) | `BUN` |

`HERO` and `HEROINE` are the scholar's and the woman's bones for a leading
part, six heads tall instead of five: who has a visage of his own gets them
from `SideBodies.get_lead`. They wear the same outfits and costumes and play
the same clips; see [Leading parts](#leading-parts).

Three more things go with any body, each a table of data drawn by one
painter, so a new one needs no drawing for each body or view:

- A costume (`SideCostume`, all in `SideCostumes`): áo dài, a suit, a tracksuit.
  It names a cut (`LONG`, `KNEE`, `JACKET`, `SHIRT`, `SKIRT`), which picks the outfit of
  that body from the table above, the colours, and what is drawn on the plain
  cloth. A dress paints its cloth without its own trim when
  `SideLook.costume` is set and calls `SideCostumePainter.paint`. The details
  (`SideTrims`: collars, buttons, hems, a badge) are put at places of a
  `SideClothChart`: how far down the cloth and how many degrees round the body.
  The chart knows where that is seen, from any side and from above. `fits` says
  whom nobody has cut it for: the strong man only has the `JACKET` ones.
  An emperor's robe is drawn with `SideCourtTrims`; `go_with` names the hat a
  man wears with a costume when the script names none.
  Two of them show skin: `has_bare_chest` (grown men) and `has_bare_legs` (grown
  women, below a short skirt that stays one closed cloth; lying down it is
  `SideSkirt.lay` round both thighs). `flared` makes the hem of one stand out and
  dyes the shorts under it: a skirt with a blouse has a waistband, a dress in one
  piece has none and flares more. `SideLook.show_skin` then gives the coat
  or the trousers the wearer's own skin colour. A body's own clothes of the
  same name, the strong man's `BARE_CHEST`, win over the costume.
- A hairdo (`SideHairdo`: braids, buns, tails, curls): one of the cuts, with
  knots, ropes and falls at places on the head. Falls that swing are strands;
  one of `PLUMES` parts into tapering ones. `SideHairDetail`s are loose locks
  before the face and fine lines; from above such locks are its `leaves`.
  `SidePalette.HAIR_ACCENT` is the second colour, of such a lock or of tips.
- What is worn (`SideAccessory`), one in each place: `face`, `pin`, `ear`,
  `neck`, `back`. `SideAccessoryPainter` draws it by `SideSpots`, which turns a
  place on the head into one in the picture for every view; a cape is `SideCape`'s.
- What blows leave on a face (`SideMark`): lumps, a swollen cheek, bruises,
  blood, cuts, scars, a plaster, any number of them. `SideLook.marks` are there
  for good, `SideFace.marks` for as long as the film says. Each has its lines
  once from the front and once from the side, and `SideMarkPainter` bends them
  onto every head: stains under the eyes and mouth, blood and cuts over them
  and under the hair, lumps through the hair and under a hat. A lump stands on
  a place of `SideSpots`, so it turns with the head. All lie on the side that is
  near when the figure looks right; seen from its other side they are mirrored
  with it, except one `is_on_left`, which keeps to its owner's left. A growth is
  a lump with `growth_colors` and a mark that it `leaves` when it drops off.

All but the child take every weapon: `NONE`, `SWORD`, `SPEAR`, `CANE`,
`BROOM`, `BOW`, `STAFF` (a mage's), `TORCH`, `WAND` and the four with a shield
(`SideLook.SHIELDS`): `SHIELD` with a sword, `SPEAR_SHIELD` with a short
spear, and `SLUNG_SHIELD`, `SLUNG_SPEAR_SHIELD`, where it hangs on the back
until there is a fight. What is strapped on rather than held (a shield, a
quiver, the bow between shots, a beast's tail) is `SideLoadPainter`'s: before
the whole figure, in profile between body and near arm, or after it, by what
is nearer. Armour (`SideArmorPainter`) lies over any coat: a dress calls
`paint_chest` once its sash is on. From front or back that paints the
shoulders too, one with the chest and behind its bulge; in profile the near
shoulder comes last.

`race` changes the head and the colours, not the skeleton (`SideRace`):
`WOLF` and `FOX` have a muzzle, ears on top and a tail, `DEMON` and `DRAGON`
horns, `WOOD` leaves, `STONE` cracks; `GHOST` is only pale.

The old couple's coats are cut to a `SideElderBody` (hump,
thickness of the limbs) and are worn by those two only.

A small body scales more than its limbs: `way_scale` how far and high a clip
goes, `hand_scale`, `figure_scale` (the finished figure beside grown
ones), `stature` (shade, head height, camera), `pace` (how fast
it goes on stage). A pose can spread each arm sideways (`oF`, `qF`), and make
a face of its own (`eyes`, `lips`, `brow`), which so far only a child's and
an old head show; without one the mood of the script shows.

### Heads

All heads share one set of landmarks, whatever the view, so a face keeps its
proportions when it turns: crown -23.8, brow -14.4, eye -11.2, foot of the
nose -7.3, mouth -4.9, chin -0.75, ear -13.4 to -7 (head space, before
`SideBody` scales it). `SideHead` paints in a fixed order for the views
`SIDE`, `QUARTER`, `FRONT` and `BACK`; a type of person (`SideWomanHead`,
`SideManHead`, ...) only fills in its steps. `SideHeadLines` and
`SideHairLines` hold the traced outlines, `SideSkull` the skull,
`SideFeatures` eyes, brows, nose, mouth and ears, `SideExpression` the face,
`SideHairCut` the cuts, `SideNeck` the neck. An ear has no line where it
meets the head and nothing is inked below it; hair covers the nape down to
the collar, and a bare skull flows into the neck.

Half turned, the ground is looked down on a little: the near foot stands
lower in the picture than the far one. A stride then looks shorter, so
`SideMotion` steps faster by as much, or the feet would slide. While the arms
swing (`SidePose.SWING`), the far one is painted on one side of the trunk for
the whole stride instead of jumping as they pass.

Turned three quarters away, the far arm is thinner, shorter and closer to the
trunk (`SideFrame.far_arm`); a dress paints it through
`SideSubject.paint_far_arm`.

### Faces

One table, `SideMoodFaces.FACES`, holds every mood for every head, old and
young: how open and slanted the eyes are, where they look, the brows (raise,
slope, one higher than the other), the lids, the mouth and how far its corners
go, cheeks and folds. A mood names only what differs from the calm face, which
is the approved head and must not change. `SideFeatures` draws the numbers.

- What wins, from weak to strong: the mood, a face the clip makes (`eyes`,
  `lips`, `brow`), the pose's `feel` (`SideFeeling`). Speaking opens the
  mouth in the shape of the mood: an angry one shows teeth, a bitter one
  turns down.
- A face flows to the next in about 0.2 s (`SideFace.flow`, on the owner's
  clock `SideFace.time`). What cannot be in between, such as the kind of
  mouth, changes at once.
- Nothing beside the head: a feeling shows in the face, the rest is the
  stage's effects.

A person with a face of his own has a `SideVisage` (`SideLook.visage`): the
set of eyes and brows, bones added to his type's `SideSkull`, the hairdo he
wears and the colours that go with them, unless the script says others. So he
is known in any clothes, and by the locks before his face under a hat. Moods
move it like any face, because it bends the same lines after `SideExpression`
is read. Without one the head is the approved one, pixel for pixel. A new one
is an entry in `SideVisage._make_all` and a word in the vocabulary's `visages`.

His `relief` puts soft shade on the planes of the face (`SideRelief`: cheek,
nose, sockets, lips), under the lid and on the hair's lower back. It is made of
his own skin and hair colours, so it suits any scene's light. Keep it low (0.4 to
0.5): the user chose it fainter than faint. His hairdo then brings its own light,
`SideHairDetail.glow` for a band and thin strands, in place of the cut's shine.

To add a mood: a line in `FACES`, a voice in `ScreenplayVoices`, words in the
vocabulary, then look at it from the side, three quarters and the front,
silent and speaking, on a woman, an old man and a child.

### Leading parts

`SideSubject.is_lead` is true for `HERO` and `HEROINE`. What it switches on is
drawn for them alone; everyone else must stay the approved drawing, pixel for
pixel, so test for it before changing a shared painter.

- Face: `SideVisage.fine` is a `SideFineFace`, the outlines and features of one
  person as paths for the front, three quarters and the profile.
  `SideFineFeatures` paints and bends them by the same `SideExpression`.
- Clothes: quieter shades (`SidePalette`). A man's gown is no skirt: the two
  halves crossed on the chest run on under the sash as two flaps, slit before
  and behind, one round each leg (`SideSplitGown`). A woman's stays closed.
- Collars: `SideNeckRing` is a level ring round the neck that turns with the
  view. Bands, laps and turned-down leaves are given by the turn round the
  neck, a height and a width, so a new collar is right from every side.
  `SideCostumePainter.make_ring` gives none for other people and from above:
  `SideTrims` then draws on the cloth as before.
- Sitting: on a bench the cloth lies on the seat and falls over its edge
  (`SideSeated`).
- Moves: `HERO` has a critical of his own (`clip.lead_critical`): sword over his
  head in both hands, a low leap, the cut running on to the far hip.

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
   At `"hilt"` and `"draw"` the near hand is across the body, at the other
   hip (`SidePose.ACROSS`): `SideCross` solves that arm in depth, elbow out
   to its own side, so the wrist is not folded back and the hand is on the
   hilt from every side. While the blade slides, the hand stays on the line
   of the scabbard and comes nearer where the arm is too short for the
   clip's pull. The frozen reference has a flat arm there and is not
   compared for it.
   Held in one hand, forearm and weapon make less than 160 degrees. When a
   clip asks for a straighter line, `SideHaft` drops the palm below the
   forearm, so the haft passes under the arm (`haft_clearance`) and never
   through it; clips need not care. A planted shaft is left alone. A blow
   looks firmest with the arm stretched out and the blade some 12 degrees
   above the forearm.
4. `adapt` makes the common clips playable with the weapon in hand, and
   `carry` says how the arms carry it when walking and running.
5. Blows say when they land (`on`, `hit` keys) and `SideMoves.LUNGES` how far
   they go, so that `SideMotion.reach` brings them to the target. A weapon
   that `is_ranged` strikes from where it stands: its clips are in
   `SideMoves.MISSILES`, and the stage flies the arrow or the light.
6. A body may have its own manner: `SideBody.manners` puts a clip of its own
   in place of one (the woman strikes with the palm, the fighter's fists
   stay up, the slender man bows deeply and laughs behind his sleeve, the
   stout man holds his belly). `SideBody.overhead` moves a hand held up over the
   head where a short arm would hide the face.
7. `SideBody.is_harmless` is for children: `SideMotion` and `SideCasting` give
   it no weapon, `SideMoves.CALM` a calm clip in place of every fight, and
   `ScreenplayParser` tells the writer when a script arms a child or makes it
   fight.
8. `SideBody.stoop` bends a chest further than every clip says.

A shield has rules of its own, set by the project's owner (`SideShield`):
one hand holds it, the other the weapon, which is always drawn, so there is
no scabbard and neither hand helps the other. It parries *outwards*, showing
us its inside, and stays open until the answer has landed; no clip pulls it
in to the body. The weapon waits level at the waist and hardly rises over
the shoulder. Out of a fight the shield faces ahead, nearly on its edge
(`sk` -14), a sword hangs, and a spear stands upright before the figure, on
top of the hand, the elbow at some 100 degrees; running, either points
ahead. A sword that would go into the ground (on one's knees, on a bench,
lying down) is turned up ahead by `SideFrame`. Hand places of these clips are `Vector3`s: ahead, down and out from
the shoulder (`SideKeys.reach_out`). `sk` and `st` turn and tilt the shield,
`slung` goes from hand (0) to back (1). `SideWeapon.turn` changes a pose for
the side it is seen from: from front and back the arms are held away from
the body, a level point goes up so it is not a stump, and in a guard one
foot stays ahead of the other.

**A figure moves exactly as its approved preview does.** The owner approves a
preview page first; every pose, easing and moment of a clip is then taken from
it, not made up here. For the shield `Tests/side_shield_reference.json` holds
joints of that preview (`Tests/side_shield_test.gd` compares them), in the
scholar's body, whose units are the preview's own; other bodies scale it.
Lengths along the ground in a clip are divided by that body's `leg_scale`,
hand places by its `arm_scale`. The easing `"s"` is the preview's smooth one
(`"io"` is steeper). A preview has no opponent, so the way to one is not in
the clip: `SideMoves.get_approach` gives what is left of it, and the pose
field `close` (0..1) says how much of it is behind us; the figure leaps it
low before the blow and hops back after.

Everyday clips (`SidePauperClips`: cough, cold, begging, eating,
sitting, pleading, thanks) are for every body too. Two pose fields
serve them: `shake`, how hard one shivers, and `prop`, what the near hand
holds.

9. A cane or broom can be *planted* (`plant`): its tip stands at `kx`, `ky`
   on the ground and the arm is solved onto it on every frame, so neither
   slips. Out of the arm's reach the tip lifts. `loose` leaves it standing
   alone while the hands are busy. `SideBody.cane` makes it to measure.

10. A torch or a wand (`SideRod`) is held in the whole fist, never between
   two fingers. The forearm rises and the rod leans back from it, so the two
   make a small angle; to reach ahead or down the whole arm goes there. A
   staff is held in both hands, the far one towards the light (`span` below
   0), except to slam it, to let light fly and for gestures. `sa` points from
   a staff's light to its foot; `SideShaft.get_aim` and `get_head` say where
   any shaft's working end is.
11. Turned to or from us a light stays beside the face, not before it:
   `SideRod.open_out`, `SideStaff.open_out` and `SideCane.place` move arm and shaft
   once for every clip. From the front a staff and the hands on it are painted
   last, over the sleeves (`SideSubject.is_clasping`).
   The far arm finds a staff by `SideStaff.hold_above`, its elbow out to its
   own side. Timing, poses and the slender man's steps with a light
   (`SideLightGait`) follow the drawing the owner approved frame by frame.
12. How much of a hand's fingers is seen follows from the view
   (`SideGrip.get_shown`): from the side the back of the hand with only the
   finger ends, from the front all four and the thumb, from behind none.

13. The slender man and the hero draw *into* a cut: the scabbard is levelled at
   the belt, the sword arm goes round the waist to it (`ACROSS` 1,
   `SideBody.scabbard_rise`) and the blade sweeps from the scabbard round the far
   side, so its trail is painted behind the body. Their guard and draw are
   low, and the free hand is always closed. `SideBody.blade_scale` makes
   their swords longer; beside a shield a sword stays short.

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
ends it; leaving the clip drops it. An unknown kind is passed over.
The spear critical's tiger is two kinds, `tiger_shadow` while strength
gathers and `tiger` when it springs (`SideTigerFx`).

The pose's `prop` puts a thing in the near hand, along the line a blade
would have; `use` opens, tips or turns it. `table` and `set` bring the
furniture, made to the body's measure. A hand key `{"at": point}` is a place on
that furniture, so every body writes on the paper. A figure with a spear
keeps the spear; a cane is put aside. For the clips of
`SideRestClips.needs_hands` every weapon is: shafts stand behind their owner
(`loose`), a shield goes on the back and the sword away. Beside who lies down
(`clip.lie`) shafts, shield and scabbard lie on the ground, and a prop too.

Other places for a hand: `{"hip": point}`, `{"knee": point}` and
`{"head": point}`, each from that part of the body, whatever its size;
`{"lips": point}` is as far from the lips as the arm is long, and keeps the
arm folded.
`Table.BENCH` is a bench while `set` goes to 1, and gets a table with a
teapot as it goes on to 2. `Table.BOARD` is a table with a stool; from 1 to
2 a meal is laid on it. On the stage this furniture is that of the scene:
with a `SidePlace` (`SideFigure.take_seat`) the figure paints the scene's
table in place of the clip's, leaves out the stool, and is lifted to its
height. Without one, as on the page of characters, the clip's own is painted.

### Low down: knees, bench, table

`SideMotion.Posture` says how low a figure is, and `SideGestures._LOW` what
that means, a row each: hip and feet, the clips that take it there, the
gestures that can be made there, the clip it rests in, the one that gets it
up, and what it plays instead of another clip (a meal at the table is not the
bun eaten on the ground). `SidePuppet` keeps the posture until a clip that
does not belong there, and `act.rise` takes the posture's own way up. A new
posture is a row there.

### Climbing

`SideClimb` takes a figure up, over or into something of any size. The clip
(`SideClimbClips.clips`) says how the body bends, the way beside it (`WAYS`,
as many keys of the same length) where the body is by then and what each hand
and foot holds: half widths of the top from its middle, units of the arm's
reach on from there, and how far under the top. So the hands lie on the very
edge whoever climbs. Weapons are put away; a spear or cane stays in the near
hand, and the other one climbs. A new climb is a clip with its way and a row in
`StageClimbs`.

### From the front

A clip is written from the side: it says how far ahead and how high a hand
is, not how far to the side. When the view turns to the front (`is_full`):

- `SideFront` places the hands sideways from where they are: at the face, on
  the chest, in each other, on the thighs, stretched up beside the head.
  Clips made for the front (`inF`, `inB`) say it themselves and are left
  alone, and so are a shield bearer and two hands on a shaft.
- `SideLap` paints legs and coat of whoever is low (hip under `LOW`) as
  solids, with the painters of the view from above, and their bench.
- Who lies down, or folds up near the ground (`SideKeys.folds_up`: begging,
  wailing, crouching), would be a head or two soles, seen level with the
  ground. `SideMotion.get_low_pitch` says how steeply to look down on them
  instead, and `SideFigure` has them painted by `AbovePainter`, as from a
  raised camera (`is_seen_from_above`). Half turned, only who lies is; who
  folds up keeps the drawing of the side view.
- `SideHead.get_bow` lowers the features and the hair of a bowed head, and
  the pose's `aside` moves them as it is shaken.
- `SideFurniture.paint_end_on` puts desk, tea table and brazier before the
  figure; `SideDress._paint_drawn_weapon` paints a sword or a bow in the hand.

Nobody is flat behind when seen from the side, standing, walking or running, and
the buttocks round out further the more the hips are bent
(`SideSeated.get_buttocks`). Cloth goes round them and then falls:

- a closed skirt with `SideSeated.fill_out`, after `SideSkirt.cut`; it stays closed,
  and its folds follow;
- a trouser leg with `fill_leg`, or `get_trouser_seat` as a piece of its own;
- a short flap that is open at the sides with `hang_flap`.

`SideBody.seat_size` says how big they are on a body. A new dress uses one of these
three; `side_rest_test.gd` fails for clothes that are flat behind. The stout man's
are in the slices of `SideStoutShape`.

`SideMoves.keeps_facing` says whether somebody who has turned to us stays so
for a clip. A new gesture that looks right from the front is a row in
`TO_US_CLIPS`, and in `AIMED_CLIPS` too if it is made to somebody.

### Reading

A book or a letter lies in both hands and `SideReading.get_page` turns it:
square to the line from the reader's eyes to the page, top edge up, never
flatter than `_STEEPEST`. It is worked out from the pose, so no clip and no
body can turn it away. The pose's `watch` (0..1) sends the eyes to the page,
or to what the near hand holds, and lowers the lid; from the front the hands
come together to its two edges.

A prop of the store that a script gives to somebody is `SideMotion.carried`
(`SideCarried`), whatever clip plays: it bends the arms that hold it and is
painted between them. See [Props](props.md).

### From above

`SideFigure.pitch` and `CreatureFigure.pitch`, in degrees, swap the drawing
for one of `Above/`. The motion is the same: every clip and gait works.

- `AboveView` projects points in space (x ahead, y up, z to our side) and
  gives the outlines of limbs, balls and lofted rings. `AboveSolid` lifts the
  joints of a `SideFrame` into that space. The scabbard hangs further out
  there than it is drawn from the side, so an arm at it (`SideFrame.across`)
  is solved again.
- `AbovePainter` sorts a person's parts by depth: `AboveDress` (clothes, one
  row of cuts per outfit), `AboveHead` (skull, face and hair wrapped round a
  ball), `AboveHat`, `AboveGear` (weapons, furniture).
- `AboveCreature` is an animal's: `AboveBeast` (a barrel between the back and
  belly of the `BeastFrame`, with `AboveBeastHead`) and `AboveBird`. A rider
  is an `AbovePainter` on the horse.
- `SideFigure.see` and `CreatureFigure.see` say where a point of the side
  view is on the picture. Effects stay side drawings, laid down a little.

A new outfit, hair, hat, head or tail needs its shape there too.

### Hurt and grief

`SidePainClips` has the ways to be struck (`hit_face`, `hit_belly`,
`hit_back`, `knocked_back`, `wounded`), shocked (`shock`, `gasp`, `collapse`)
and heartbroken (`grieve`, `clutch_head`, `wail`), once for all bodies. The
pose's `feel` is the face that goes with the moment (`SideFeeling`: pain,
ache, shock, numb, grief, wail); it lies over any head and any mood, and
grief and wailing bring tears. `mood.shock` and `mood.grief` show the same
faces while someone speaks.

- A hand goes to the hurt. With a spear or a cane it is the far one
  (`SidePainClips.change_hands`); a shield bearer keeps both on his arms.
- Who is thrown on the back has spear or cane on the ground beside him
  (`lay_down`); a sword stays in its scabbard.
- On the heels already, `collapse` and `wail` go on from there (`start_low`).
- Children are never struck: `SideMoves.CALM` gives them shock, a stumble or
  sinking to the knees instead.

### Things done with the hands, ropes, wounds

`SideDeedClips` (tear, fold, give, take, pick up, pry, knock, hold hands...)
and `SideOrdealClips` (ropes, rocks, being dragged, a bandaged leg, carrying)
have these once for all bodies.

- What comes and goes with a clip is a `SideProps.Held` that `SideDeeds` paints:
  a sheet being torn, a strip of cloth, a rope, a root round the shin. A thing of
  the prop store stays a `SideCarried`; in the clips of `WITH_IT` the hand leads it.
- `PARTNERS` names the clip that somebody else answers with. Hands that hold each
  other meet at `SideMotion.meeting`, which the stage sets for each pair.
- `wrap` is how much of a bandage the near shin has; `SideMotion.bandaged` keeps
  it after the clip. A long gown covers it when its wearer stands.
- `LIMP`, `CRAWL` and `CARRY` are gaits, so any distance fits them.
- Somebody on another's back sits in a `SideSeat` that `SidePiggyback` lays anew
  each step from the bearer's trunk. So both can be of any body, and who is
  carried can speak and gesture. The bearer bends less by as much as the body is
  bent already (`straighten`), or an old man's back would lie like a table.
- The bearer's near arm goes round the carried thigh: seen from the side
  `SideClasp`, a child of who is carried, paints it once more over them. The two
  are painted on the same steps, or one would shake on the other.
- The last 14 frames of a loop go over into the round before (`get_seam_share`),
  so a clip begins again without a jump. A loop never reaches back into the way
  to the first key; `side_deed_test` looks at every seam.

### Hunger, thirst, fainting and dying

`SideFrailClips` has these once for all bodies, children too. The faces are
`SideFeeling`'s dizzy, parched and lifeless.

- Hunger and thirst go on until something else happens, also while speaking,
  and are done sitting or kneeling as well.
- `act.faint` ends face down and still breathes; `act.die` ends on the back
  and does not move again. `act.fall` stays the quick fall of a fight.
- Whoever is down already goes on from there (`start_low`). From lying,
  fainting is a clip of its own (`clip.faint_lying`).
- A spear, cane, broom or staff slips out of the hand and lies along its
  owner (`drop_shaft`); a sword stays in its scabbard, a torch lies by the hand
  that still has it (`lay_light`). A shaft measured from its butt lies at
  `SideRestClips.LAID_BACK`.
- From above, or lying end on, a shaft in no hand is placed by
  `SideFrame.lone_shaft`, not by the hand.
- Animals lie down for `act.die` as they do for `act.fall`.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `SideFigure.new(look)` | node | `motion`, `look`, `face`; draws only on `refresh()` |
| `SideMotion.play(id, keeps_facing := true, posture := STANDING)` | method | Eases into a clip; with `false` it turns to the side first; `posture`: made on the knees, on a bench or at a table |
| `SideMotion.go(gait)` | method | `travel` (rig units) drives the feet, so a standing foot never slides |
| `SideMotion.step(seconds)` | method | The only source of time |
| `SideMotion.view_aim` | property | From where the figure is seen, in degrees beside its own pose: 90 from before, -90 from behind. Walking and running then use the clips drawn for those views; hair and cloth hang still at once |
| `SideMotion.reach` | property | Stretches a clip's way ahead so that blows land at any distance |
| `SideMotion.frame.at[SideRig.<joint>]` | property | Where a joint is seen |
| `ShapeCanvas.make_mesh()` | method | What was recorded as an `ArrayMesh` to draw again and again, instead of `commit` |
| `SideFigure.make_mesh(pixels)` | method | The figure as it stands now, as such a mesh; `pixels` a rig unit will have |
| `ShapeCanvas.fill/stroke/push_clip/push_cut/commit` | methods | Shapes with soft edges in one draw call; `tolerance` and `feather` in the caller's units |

## How thick the lines are

`SideLine` alone decides it, for people, animals and props. Painters go on
giving the widths of the first drawings (an outline is `SideBrush.LINE * 2`,
half of it under the fill) and the brushes, `SideBrush` and `BeastPen`, draw
them finer:

| Line | Drawn |
| --- | --- |
| Outline (`ink`, `flush`, `draw`) | A quarter as wide (`WEIGHT`), never finer than `LEAST_PX` pixels of the picture, so that small and far figures keep it |
| Ink under a coloured line | `line_around(points, core, edge)`: the colour's `core` stays, only the `edge` beside it thins |
| A fine line of its own: lids, mouth, folds | Half as wide, or faces would fade |
| An ink seam inside the clothes (`seam`) | As fine as the outline shows |
| A coloured band | As given |

What starts a drawing (`SideFigure`, `CreatureFigure`, `PropPiece`) first
calls `SideLine.set_pixel` with the size of a pixel in its own units. A line
drawn straight on the canvas asks `SideLine.outline`. With lines this fine
nothing hides a corner: give outlines enough points (`SideBrush.curve`,
`limb`, `dot`); `tolerance` drops those too small to see.

## How to extend

| New | Where |
| --- | --- |
| A character of a type there is | nothing: a `SideLook` with its colours, or the traits of a screenplay |
| An outfit with a shape of its own | an entry in `SideLook.Outfit`, its colours in `SidePalette`, its painter in `SideDress.get_dress`, its word in a `SideWardrobe` |
| A costume | an entry in `SideCostumes.make_all`, a word in the vocabulary's `builds`, a place in the lists of `ScreenplayDresses` |
| A hairdo | an entry in `SideHairdo._make_all`, a word in `hairs` |
| Something worn | an entry in `SideAccessory._make_all`, a word in `accessories` |
| A mark on the face | an entry in `SideMark._make_all`, a word in `marks`, a place in `StudioChoices.EFFECT_GROUPS` |
| A hat drawn for all views at once | an entry in `SideLook.Hat` and `SideTurnedHat._make_all`, its word in `SideCasting.HATS` |
| Hair | an entry in `SideLook.Hair`, a `SideHairCut.Kind` with its lines and the head's `_CUTS`, its loose strands in `SideCords`, its word in a `SideWardrobe` |
| A head | a `SideHead` in `Head/`, a `SideBody.Head` entry and its line in `SideHeads` |
| A hat | an entry in `SideLook.Hat`, its outline in `SideHatLines` and painter in `SideHat`, its word in `SideCasting.HATS` |
| A people | an entry in `SideLook.Race`, its outlines in `SideRace`, its word in `SideCasting.RACES`, its colours in `SideCasting.RACE_COLORS` |
| A weapon | an entry in `SideLook.Weapon`, a `SideWeapon` with its clips, an entry in `SideWeapon.get_weapon` and in `SideCasting.WEAPONS`, its painter |
| A move | a key list in one of the clip files (a new file goes into `SideClips.get_tables`; never gather another class's static variable in one of your own, which may load first and keep it empty) and, for scripts, an entry in `SideMoves` |
| An effect | a row in `SideFx`'s table and a function that paints it, its name in a key's `fx` |
| A thing to hold | an entry in `SideProps.Held` and its painter, `prop` in a clip |
| Something to read | an entry in `SideProps.Held`, its size and painter in `SideReading` |
| A dish on the table | a row in `SideMeal.DISHES` |
| A shaft that is no spear | a constant in `SideShaft`, a `SideCane` of its own |
| Something that shines | a constant in `SideShaft` after `STAFF`, a `SideRod` or `SideStaff` of its own, its shape in `SideRodPainter`, its light in `SideLight` |
| Another type | an entry in `SideBodies` with its measures and gait, a head and a dress, a `SideWardrobe` under its body word |

## Tests

`Tests/side_rig_test.gd`: `ShapeCanvas`, joints and strands against the
reference, every clip played after every other without a jump, blows that
reach near and far targets, the sword put away by itself, feet that do not
slide, every outfit in every view as sound triangles of bearable size,
who is cast, and which hurts last, bring tears or leave one on the ground.

`Tests/side_combination_test.gd`: the weapon standard for every body with
every weapon (a clip for each action, blows that reach, hands that stay on
the shaft, feet on the ground, no jumps), a cane that does not slide,
lights held in a closed hand and off the face,
a thrown spear, effects that come
and end, a brush that stays on the paper, every outfit, hair and hat of every
wardrobe, with armour and for every people. `-- --body=OLD_MAN`
tests one body, `-- --body=NONE` the rest, so they can run side by side. CI
tries every body on `master` but only one on most pull requests (see
[Build](../build.md#ci)).

`Tests/side_casting_test.gd`: which body, clothes, weapon and hat the words of
a script give, that any single word of the vocabulary gives a figure, and
what the poor man holds and rests in.

`Tests/side_child_test.gd`: the words for children, that none holds a weapon
or strikes, whatever is asked, that their arms rise in front, their pace and
size.

`Tests/side_shield_test.gd`: a shield's rules above, for every body with
every weapon that goes with one.

`Tests/side_rest_test.gd`: for every body with every weapon, a page that
faces the eyes and eyes that look at it, chopsticks that come to the lips
and never stand in the rice, folded arms,
hands that are free for both, loops without a jump of the furniture,
postures that last and the words for all of it.

`Tests/side_deed_test.gd`: every phrase and body of the deeds and ordeals, a note
that goes from hand to hand, a book picked up, somebody carried and set down.
`Tests/side_frail_test.gd`: who has died is still and who has fainted breathes,
shafts that end on the ground, nobody who lies stands up first, a stout trunk
that stays whole lying down, hunger and thirst that go on, and the words for
all four.

`Tests/side_front_test.gd`: for every body seen from the front, hands at the
face and in each other, heads above the ground, lying across the
picture, hips seen beside a head bowed to the ground, a sword
and a bow that are seen, and who stays facing us.

`Tests/climb_test.gd`: for every body, hands that keep to the edge of things
of several sizes, a way without a jump, the words and what they refuse, props
that stand apart, and one who gets on a horse and down again.

`Tests/side_stout_test.gd`: the words that dress a stout man, his clothes and
hats in every view, a belly that swings and comes to rest, a raised arm that
leaves his face free.

## Performance

A figure is one draw call of 4,000 to 9,000 triangles; armour, helmet and
shield add some 1,000, or 2,700 seen from the front, a torch or a staff
1,000 too. Painting costs about
1.6 ms (a child), 2 ms (the woman, the slender man, the stout man) to 3.6 ms (the
bare-chested man; the old couple 3.1 to 3.5) on a desktop core and a
1/30 s step of the motion 0.6 to 1.1 ms, so the stage repaints it 30 times a
second in action and 15 at rest, and the curves are only as fine as the
pixels need.

A fighter's critical with its rocks averages 3.4 ms and peaks at 13,300
triangles for a few frames; the swordsman's costs what his other cuts do.

Seen from above, a stage of four with a rider costs as much as from the side
(2.4 to 2.8 ms a step against 2.3).

On its way to a later moment (`SideMotion.is_hurried`) a motion goes in long
steps, solves the skeleton only when somebody asks for its `frame`, and leaves
out hair, cloth and traces. Seated, climbing or with an effect under way it goes
as carefully as ever.

## Known limits

- From above, a face of one's own shows only its colours and hair, and a
  leading part has the collar and body drawing of everyone else.
- Someone who turns past about 57 degrees changes from the side drawing to
  the front one within a frame.
- From behind, hands before the body are held out beside it, and who is low
  has the legs of someone standing.
- From above, worn patches on a poor man's cloth are left out.
- Fights and the roll are made for the side; a camera in front sees them come
  towards it, a blade that points at it as a stub.
- A figure that fades in shows its overlapping pieces.
- Strong, stout and poor women share the woman's slender body; a poor one
  only has worn cloth. Modern clothes are cut for grown women and slender
  men.
- A child's butterfly, kite, chalk squares and tree of the reference are not
  ported. Clips
  written for a child look plainer on grown figures, whose faces do not
  follow them.
- The stout man's everyday scenes of the reference (eating, carrying
  a tray, picking up a coin) are not script
  actions yet.
- Of the swordsman's preview, the dash through bamboo, the leap, and the
  paper background and seal of his critical are not ported.
- Writing at the desk is mirrored while the writer faces left; the sheet
  shown at the end always reads right.
- The poor man of the reference also carries a sack of rice; that needs
  things that lie on the stage, which there are none of yet.
- A climb itself is seen from the side or from above; who sits on the statue
  by then can be filmed from in front and behind.
- An old man's beard is
  long or not there; the old have no modern clothes or bare chest.
- Of the old couple's preview, leaves under the broom and words in the air
  are not ported.
