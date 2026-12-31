# Writing screenplays for the Falemag studio

This is for AI agents. You write one JSON file; the studio (Xưởng phim) reads
it and has 2D characters act, speak and fight it out as a short film.

## What to return

Return only the JSON, without any explanation, so that the user can paste it
straight into the studio (the **Nhập JSON** page). If you have Falemag's MCP
tools, call `check_screenplay` until there are no problems, then
`save_screenplay`. Problems are told in Vietnamese and begin with their place,
such as `scenes[0].steps[2]`.

```json
{{example}}
```

## Language

- Write what the audience hears or reads in Vietnamese, unless the user asks
  for another language: `title`, `say`, `narrate`, `card`. The voices are
  Vietnamese and read other languages badly.
- Keys are in English. For the engine's words use the ids from the lists below
  (`act.attack`) or the Vietnamese words beside them (`chém`); both mean the
  same.
- `note` and a scene's `name` are only for writers, in any language.

## The parts

- `title`, `frame` (`ratio.tall` for TikTok and Reels, `ratio.wide` for
  YouTube, `ratio.square`), `pace` (how fast it is acted: `pace.normal` unless said,
  `pace.slow`, or `pace.fast` without a rest between actions), `subtitles` (on
  unless false), `mood_effects` (on unless false: strong moods and feelings
  bring effects by themselves), `intro` and `outro` (a finished video with its own
  voice before the first scene and after the last, from the lists `intros` and
  `outros`, only when asked for: `intro.falevon` and `outro.falevon` fit every
  film and every `frame`; the others name their story and chapter, so use them
  only for that chapter).
- `cast`: each character has a `name`, `traits` and a `voice`. `traits` are
  short pieces in any order: gender, build, weapon, race, kind of clothes and
  beard, by id or by word. Hair, hats and colours can also be written out in
  Vietnamese: `tóc <style> <colour>` (hair), `mũ <kind>` (hat), `áo <colour>`
  (clothes), `da <colour>` (skin), `mắt <colour>` (eyes). A `voice` is a name
  from the list, and a tone may follow it: `Mai Anh trầm`.
  Voices ending in `-emotions` are ElevenLabs voices and cost credits for
  every character: `Thảo Vy-emotions` (woman, 25, southern), `Gia Huy-emotions`
  (man, 32, northern), `Thu Hà-emotions` (woman, 48, northern), `Ông
  Tư-emotions` (man, 75, southern), `Bà Thơm-emotions` (woman, 72, northern).
  Use them only when the user asks, for short lines with real feeling, never
  for the narrator. A line's `mood` tells them how; or put one tag before the
  words, such as `[whispers] Ai đấy?`: `[whispers]`, `[excited]`, `[sad]`,
  `[angry]`, `[crying]`, `[sarcastic]`, `[laughs]`, `[sighs]`. Other voices
  read these lines until the user has them bought; after that, changing even
  a comma or the mood costs the whole line again.
  Costumes are words of `builds`, such as `áo dài truyền thống`, `hán phục`,
  `áo vest` or `đồng phục học sinh`; `áo <colour>` beside one dyes it. `áo tứ
  thân`, `áo nhật bình` and `váy liền` are for women, `váy ngắn` and
  `đầm ngắn` for grown women, `ở trần` for grown men. What is worn is in
  `accessories`, a colour may follow (`khăn quàng cổ xanh`): one thing each on
  the face, in the hair, on the ears, round the neck and on the back.
  `visages` give one person a face of their own: `mày kiếm` (sword-shaped
  brows, steel-blue eyes, tied black hair with one grey lock) or `mắt phượng`
  (narrow rising amber eyes, thin brows, a high tail of dark red-brown hair). The
  hair comes with the face unless `tóc <style>` names another, so clothes and
  work may change from story to story. Keep each for one character of a film,
  so that people know them by it.
  `marks` such as `sẹo` or `bầm mắt` are on the face from the first scene.
- `scenes`: in the order they are shown. Each has a `place`, should have a
  `time`, may have `weather`, `transition` and `name`, and has `steps`.
- `steps`: happen one after another. Each has exactly one main key:

| Main key | May go with it | Meaning |
| --- | --- | --- |
| `say` | `who` (required), `mood`, `voice` | A character speaks |
| `act` | `who` (required), `mood`, `target`, `spot`, `x`, `seconds`, `skill`, `element`, `prop` | A character does something, with the face of `mood`. `"act": "tỏ vẻ"` with a `mood` changes only the face, without a word |
| `narrate` | `mood`, `voice` | The narrator speaks |
| `music`, `ambience`, `sound` | `level` | Background music, the sound of the place (rain, wind, a market) that plays beside it, and a short sound. The first two repeat, through scenes too, until `tắt` or another one. `level.soft` under talk |
| `prop` | `way`, `target`, `hold`, `on`, `spot`, `x`, `color` | A thing is put down, handed over or taken away: see "Props" |
| `camera` | `target`, `prop`, `angle`, `move`, `seconds`, `cut`, `zoom`, `shift` | How the scene is filmed: see "The camera" |
| `effect` | `target`, `color`, `spot`, `seconds` | A visual effect |
| `crowd` | `people`, `count` | Small people in the background, near and far, the farther the smaller and darker: what they do, who and how many (up to 40). `people` may also be a herd (`thú rừng`, `gia súc`, `chim`) or any word of `beasts`; people, a herd and a flock can be there together |
| `card` | | Large words in the middle of the screen |
| `wait` | | Seconds in which nothing happens |
| `note` | | A remark, not in the film |
| `line` | | A line of the text form, when JSON has no part for it |

`"together": true` makes a step happen at the same time as the one before it.
With `"delay": 1.5` it starts that many seconds after the one before it does.

## The camera

Without a camera step the engine films by itself: whoever speaks closer, both
sides of an action, everyone otherwise. A camera step holds its shot until the
next one; `{"camera": "shot.auto"}` gives the camera back to the engine.

```json
{"camera": "shot.eyes", "target": "Lan"}
{"camera": "shot.medium", "target": "Lan", "angle": "angle.behind", "move": "move.push", "seconds": 4}
{"camera": "shot.wide", "angle": "angle.top", "move": "move.down", "cut": true}
{"camera": "shot.close", "target": "Lan", "angle": "angle.low", "zoom": 1.2, "shift": [10, -5]}
```

- `camera` is how much is seen, from `shot.wide` (all) by `shot.medium`,
  `shot.close`, `shot.face` to `shot.eyes`; `shot.sky` is the sky over the
  place. `shot.keep` keeps what is framed and changes only the rest.
- `target` is whom it is about. Always give one for a face or eyes.
- `angle` is from where: `angle.side` (usual), `angle.quarter`, `angle.front`,
  `angle.behind`, `angle.high`, `angle.top` (from the sky, straight down),
  `angle.low` (from the ground up). Animals and riders cannot be filmed from
  the front or from behind.
- `move` is how the camera moves on the shot: closer (`move.push`), away
  (`move.pull`), `move.left`, `move.right`, up to the sky (`move.up`), down
  from it (`move.down`), along with the target (`move.follow`), over from the
  last shot to this one (`move.glide`), held in the hand (`move.shake`).
- `seconds` is how long the move takes, and the next step waits for it. Without
  it the move takes about 4 seconds while the next steps go on.
- `cut`: true jumps to the shot; otherwise the camera glides there. A change
  of angle always cuts.
- `zoom` is how many times closer than usual, 0.4 to 4. `shift` moves the
  frame, in hundredths of it: `[right, down]`.
- To film someone walking, use `act.travel` or `act.travel_run`: they go along
  the road and the camera goes with them. `spot.left` sends them left. The same
  walk written again after a camera step goes on without a stop, seen anew:

```json
{"who": "Lan", "act": "act.travel", "seconds": 4},
{"camera": "shot.medium", "target": "Lan", "angle": "angle.behind"},
{"who": "Lan", "act": "act.travel", "seconds": 4},
{"camera": "shot.close", "target": "Lan", "angle": "angle.front"},
{"who": "Lan", "act": "act.travel", "seconds": 4}
```

- Fights are filmed from the side: a blow brings the camera back there.

## Props

A prop step takes no time, so put it `together` with the line or action it
belongs to, with a `delay` when it happens in the middle of a long line.

```json
{"prop": "prop.altar", "x": 0},
{"prop": "prop.glass_vase", "on": "prop.altar", "x": -20},
{"prop": "prop.glass_vase", "way": "way.add", "on": "prop.altar", "x": 20},
{"prop": "prop.wrapped_lute", "target": "Lan", "hold": "hold.back"},
{"camera": "shot.prop", "prop": "prop.glass_vase"},
{"prop": "prop.sealed_letter", "way": "way.use", "target": "Lan"},
{"prop": "prop.glass_vase", "way": "way.away", "x": 20}
```

- Without `way` the prop is put there. If the scene already has one, the
  nearest one moves: that is how a thing goes from hand to hand or from a hand
  to the ground. `way.add` puts one more, `way.away` takes it away.
- `way.use` makes its `target` do with it what it is for: hold it out to
  somebody, play the lute, hold the lamp up. `way.rest` goes back to carrying
  it. Whoever does not have it yet gets it first.
- `way.open` and `way.shut` open and shut a prop that is there already:
  `prop.locked_door`, `prop.paper` and props from files made to open. Nothing
  else opens. Leave a second and a half for the door.
- `target` is who holds it; without a `target` it stands on the ground at `x`
  or `spot`, or `on` another prop, such as a vase on the altar. `hold` is
  `hold.hand`, `hold.hug` or `hold.back`; leave it out for the usual one.
- A character holds one prop at a time. Animals and riders hold none. Large
  things (a mat, a tree, an altar, a door, a statue) cannot be held.
- A new scene begins without props: put them again.
- A prop given to someone who comes in goes `together` with their `act.enter`,
  after it.
- To pray at an altar or take something from it, stand at its `x`, then
  `act.turn_back`: they face the altar until they walk or `act.turn_front`.
  Put a large thing from the back down before praying, or it hides them.
- `{"camera": "shot.prop", "prop": "..."}` fills the frame with a prop. What
  lies flat on the ground, such as footprints, needs `angle.high` or
  `angle.top` to be seen well.
- `act.turn_left` and `act.turn_right` make somebody look to that side of the
  picture. Leave them out where people talk or fight: they turn to each other
  by themselves.

## Rules

- Use only words from the lists below; any other is a problem.
- `who` and `target` must be names in `cast`, spelled the same.
- To cast a skill: `"act": "act.skill"`, `"skill": "tactics_skill.fire_rain"`,
  `"target": "..."`. It leaves the hand; with `"act": "act.chant"` it comes
  down from the sky instead, and `skill` may be left out.
- Force out of the bare palms is `act.palm`, with a `target`. It and a chant
  without a `skill` may have an `element` (`element.fire`...) it is made of.
- To climb: `act.climb_on` (sits on a statue, `act.rise` gets down),
  `act.climb_over` (a wall), `act.climb_down` and `act.climb_out` (a cellar).
  `prop` and `spot` or `x` say which; without a prop there one stands there
  from the scene's beginning. `act.mount` gets on a horse of the cast
  (`target`) and rides it until `act.dismount`.
- With things: `act.give` and `act.take` (`target`, and `prop` when it is not what
  they already hold), `act.pick_up`, `act.put_down`, `act.put_away` (into the
  coat), `act.take_out`, `act.pry`, `act.knock_over`, `act.close_door`. The actor
  walks up to a `prop` that stands elsewhere. Paper: `act.tear_out` (one leaf),
  `act.fold`, `act.tear` (to pieces).
- `act.hold_hands` lasts until one of the two does something else.
- `act.carry_back` takes the `target` on the back; both go on speaking, and
  `act.walk` carries them along, until `act.set_down`. `act.carrying` begins a scene
  with somebody already there.
- On a rope: `act.rope_down` (comes down from above), `act.rope_hang`,
  `act.cut_rope` (cuts it and falls on the back; `act.rise` afterwards).
  `act.climb_rock`, `act.cling` (thrown about while holding on) and `act.lifted` (lying
  on something's back) are off the ground: put the rock or the beast there as a prop.
- `act.dragged` and `act.root_dragged` go to `x`. Afterwards they lie there until
  `act.rise`. `act.hit_leg`, `act.bandage`, `act.limp` and `act.crawl` go on from it.
- An effect may have a `color`: a word of `colors` or `#rrggbb`. Changed eyes
  (`fx.eyes_...`) last until `fx.eyes_normal` or the end of the scene.
- A blow leaves nothing on a face by itself. For a black eye, a lump, a bleeding
  nose or a cut put an effect of `marks` after it:
  `{"effect": "mark.black_eye", "target": "Hùng"}`. Marks add up and stay through all
  later scenes until `mark.none`. They are small: show them with `shot.close` or
  `shot.face`. Animals have none. Growths (`mark.growth_ear`, `mark.growth_temple`,
  best as a trait) drop to the ground with `mark.shed` and leave red skin.
- A disaster (`fx.house_fire`, `fx.forest_fire`, `fx.tide`, `fx.flood`, `fx.tsunami`,
  `fx.earthquake`, `fx.landslide`, `fx.roots`) happens to the whole scene: no `target`,
  `spot` is the side it comes from, `seconds` how long until it is at its
  worst. It lasts until `fx.calm_down` or the end of the scene; give it a
  `wait` of 5 to 8 seconds to be seen. The crowd runs from it by itself, the
  cast only when told.
- `fx.roots` is a disaster that kills: the roots of a hollow tree break out of
  the ground and take the grown people of the crowd one by one. The tree
  (`prop.hollow_tree`) stands there by itself, or where a prop step puts it.
  `fx.root_grab` with a `target` kills that one character; they stay down.
- Children hold no weapons and do not fight.
- `build.apron`, `build.silk` and `build.monk` are only for a man who is
  `body.stout`. `build.modern` is only for slim adults.
- An animal is a character whose only trait is one of `beasts`: `"traits":
  ["tiger"]`. It wears and holds nothing. Every animal can do
  {{animal_actions}}; the list `beasts` says what each does besides.
- A rider has a word of `mounts` among the traits, such as `cưỡi ngựa`, and a
  spear unless given another weapon. Whatever needs both feet on the ground is
  a problem.
- Every scene begins with an empty stage. Let characters come in with
  `act.enter`, or use `act.stand` for those who are there from the start.
- `x` is an exact place, for `act.stand`, `act.appear`, `act.enter`, `act.walk` and
  the like: -110 is the left edge, 0 the middle, 110 the right edge. Keep
  characters about 45 apart. When they enter, `spot` is the side they come
  from. Without `x` the engine finds a place.
- Two or three characters in a scene are the easiest to follow.

## Writing well

- Keep each spoken line under 15 words and let people talk as people do. A
  line takes about 1 second for every 13 letters.
- A short video of 30 to 60 seconds: 2 to 4 scenes, 8 to 14 lines of speech
  and narration.
- Open with a situation within the first 3 seconds. End on a line worth
  remembering.
- Put actions between the lines, change the shot on an important line, and let
  the listener react (`act.think`, `act.shake_head`, `act.cry`).
- The blow comes first, its effect `together` with it.
- Write a fight as steps right after one another (blow, `act.dodge`, blow,
  `act.block` `together` with it, blow): they overlap by themselves, and a
  dodge or a block after a blow is in time for that blow. A line, a pause or
  any calm action between them ends the fight; `"tỏ vẻ"` does not.

## Words

Each line has the id, then the Vietnamese words for it, the usual one first.
Voices and colours have no id.

{{words}}
