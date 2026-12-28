# Beasts

## Purpose

The animals of films, seen from the side: horses, buffalo, cow, pig, tigers,
cat, dogs, wolf, foxes, deer, boar, bear, rabbits, chickens, ducks and heron, and the horse under a
rider. There is one skeleton for each type of body; animals of a type differ
only in measures, coat and head.

## Layer and files

- Layer: presentation. Code: `Scenes/SideRig/Creature/` (what all share),
  `Scenes/SideRig/Beast/` (four legs), `Scenes/SideRig/Bird/`, and
  `Scenes/Stage/beast_casting.gd` and `beast_puppet.gd` (on the stage).
- `CreatureRig` is what an animal can do and how it is solved and painted;
  `BeastRig` and `BirdRig` are the two kinds. `CreatureMotion` plays clips and
  gaits, `CreatureMoves` names the
  clips and gaits, `CreatureKeys` turns key lists into poses, `CreatureFx` is dust, roar
  and claws, `CreatureFigure` shows it all in one draw call.
- Four legs: `BeastKind` and `BeastKinds` (measures), `BeastCoats`,
  `BeastFrame` (joints of a pose), `BeastLeg` and `BeastFold` (standing and
  lying legs), `BeastGait`, `BeastClips`, the painters, a `BeastHead` for each
  family, `BeastTail`.
- Riders: `BeastRider` keeps a `SideMotion` in the saddle through `SideSeat`
  and is painted in the horse's canvas, under its near legs; `BeastTack` is
  saddle, bridle and stirrup.
- Depends on: [Side rig](side_rig.md) (`ShapeCanvas`, riders),
  [Screenplay](screenplay.md) (`ScreenplayBeasts`: who may do what).

## Behaviour

- Shoulder and hip joints are pinned to the trunk, bones keep their length,
  and a standing foot stays where it is: `travel` drives the feet, not time.
- Hoofed animals gallop with a nearly stiff back; clawed ones push off with
  both hind legs, stretch, and gather with a bent back.
- A clip that goes ahead (pounce, charge) leaves the animal there. `take_way()`
  hands the way over, the actor steps there and the pose steps back by as
  much, so the picture does not jump. `reach` shortens the way to meet a
  near target.
- Lying, sitting and being down last until something else is asked for, and
  getting up takes 0.7 s, or 0.4 s from sitting.
- A rabbit has no walk: it hops (`BeastKind.is_hopping`), slowly or fast.
- An animal goes at the pace its gait was drawn for, so its legs move as on
  the design page: a horse gallops across the stage in about half a second.
  "trong N giây" slows it down. A walk that would take over 6 s becomes a
  trot, or a run for birds.
- On horseback the rider's upper body does what any figure of that weapon
  does. What only a horse does ("hí", "chồm", "gặm cỏ") goes to the horse, and
  a bare-handed attack makes it rear. When a rider falls, the horse lies down
  and the rider sinks onto its neck.

- Getting on and off is a clip of the rider (`clip.mount`, `clip.dismount`):
  beside the horse the figure is painted before it, and `SideSeat.share` takes
  it into the saddle.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `CreatureRig.make(id)`, `has_animal(id)` | static methods | `horse`, `tiger`, `nine_tails`, `duck`... |
| `CreatureRig.can_play(clip)`, `has_gait(gait)` | methods | |
| `CreatureFigure.new(rig)` | node | `motion`, `rider`; draws only on `refresh()` |
| `CreatureMotion.play(clip)`, `go(gait)`, `step(seconds)` | methods | `step` is the only source of time |
| `CreatureMotion.travel`, `reach`, `speech` | properties | Way gone and stretch of a clip, in rig units; mouth open 0..1 |
| `BeastCasting.find_move(action, actor)` | static method | The clip, its length and blows; null without one |

## How to extend

| New | Where |
| --- | --- |
| An animal of a type there is | a row in `BeastKinds` or `BirdKinds`, a coat, a row in `ScreenplayBeasts.OWN`, its words in `vocabulary.tres` |
| A head | a `BeastHead` or `BirdHead` and its id in the kind |
| A move | a name in `CreatureMoves`, a key list in `BeastClips` or `BirdClips` and a row in `BeastCasting.CLIPS` |
| A gait | a pose function in `BeastGait` or `BirdGait` and a row in `BeastCasting.GAITS` |

## Tests

`Tests/beast_test.gd`: the words, what an animal or rider refuses, every animal
in every clip and gait as sound triangles near the ground, a clip for each
action a script may ask of it, strikes that stop before their target, riders
of every body with every weapon, and a leap that lands where it was planned
without a jump on the way.

## Performance

Films come first here: curves are as fine as on the design page also in a
close-up, and the stage repaints an animal 30 times a second, at rest too.
One draw call of 7,000 to 12,500 triangles; a rider adds 5,000 to 9,000.
Painting costs about 3 ms for a bird, 5 to 7.5 ms for the others on a desktop core.
Animals take about 9 MB, loaded only once a script has one: `CreatureRig` and
`StagePuppet` name them by path, and the stage speaks of moves through
`CreatureMoves`.

## Known limits

- Side view only.
- Deer snort like a horse, a boar grunts like a pig, a bear snarls like the
  tiger, and a rabbit is mute, until they have sounds of their own.
- Dogs lend their snarl and whimper to the wolf, foxes share theirs; see
  [Audio](audio.md) for the lion behind the tiger.
- Only horses carry a rider. Children get on and off as onto a statue.
- Riders have no cane or broom.
