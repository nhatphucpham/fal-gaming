# Stage

## Purpose

Performs a [screenplay](screenplay.md): characters who act, speak and
fight, effects, places, weather, camera, subtitles and sound, on screen in
the studio or filmed to an MP4. It decides nothing about a story.

## Layer and files

- Layer: presentation. Code: `Scenes/Stage/`, `Scenes/Studio/`,
  `Tools/render_screenplay.py`.
- `StageTimeline` gives every cue its start, length, places and moment of
  impact before anything plays, from the length of the voices.
- `StageFight` lets the steps of a fight overlap while it plans.
- `StageView` runs it. A `StageActor` knows where someone stands and what
  the script asks; its `StagePuppet` is the body. `SideCasting` dresses the people
  (`SidePuppet`, moves in `SideMoves`; see [Side rig](side_rig.md)),
  `BeastCasting` knows the animals and riders (`BeastPuppet`; see
  [Beasts](beasts.md)).
- Also: `StageMouth` (the mouth follows the loudness of
  the voice), `StageBackdrop` with
  `StagePlaces` and `StageLight`, `StageWeather`, `StageFx`, `StageFrameFx`,
  `StageScreenFx`, `StageCaptions`, `StageCamera` with `StageShots` (which
  shot to take when the script does not say), `StageAudio`.
- `StageClip` shows a film's intro and outro, finished videos, over all of it.
- `StageLens` is from where the stage is seen, `StageCameraMove` how the
  camera moves on a shot. Behind the actors `StageBackdrop` shows the place's
  layers from the side, `StageAvenue` when looking along the road,
  `StageAerial` when looking down, and `StageSky` over all of them.
  `StageProps` draws the things of a place and `StageGrounds` says what lies
  where, for all three.
- Effects live in `Scenes/Stage/Fx/`. `StageEffects.table` holds one
  `StageEffect` (how long, how it moves the camera and light, which painters)
  per id; the painters are in `FxFire`, `FxMagic`, `FxFight`, `FxSky`
  (weather), `FxFrame` (the whole frame), `FxFeelings` and `FxEyes`. `FxShot`
  is one effect being played, `FxPen` the brushes, `FxPalette` the colours.
- `Scenes/Stage/Crowd/`: `StageCrowd`, the small people and animals between the backdrop
  and the cast. Each is a `CrowdWalker`, who plans its own legs; what it looks
  like is a `CrowdReel`, one look doing one thing, filmed into meshes that all
  who look like that share. A `CrowdLook` knows how to film it: `CrowdPerson`
  or `CrowdAnimal`. `CrowdCasting` says who they are.
- `PropKeeper` shows the props a script puts there or into someone's hands
  (`PROP` cues; see [Props](props.md)); `shot.prop` films one.
- `StageRooms` paints the insides of a temple and a tent.
- `StagePlace` (`Scenes/Stage/Places/`) is a place with a script of its own:
  its four layers, what stands beside its road and what lies on its ground
  from above. `PlaceParts` holds what several of them share (flames, palms,
  jars, lattices, pagodas). Things stand at `StagePlace.FOOT` in the near
  layer; in the ground layer everything lies flat, because that layer leans
  as the camera goes sideways, and `StageBrush.get_size_at()` says how large
  it is there. `StageBrush.fade()`, `crease()` and a soft `blot()` are for
  light, joints and haze: a see-through `quad()` or `poly()` shows its rim.
- `StageWoods` paints the old forest, the one place too large for
  `StagePlaces`.
- `Scenes/Stage/Disaster/`: `StageDisasters` plans what happens to the whole
  place and has one `DisasterPainter` for each kind (`DisasterFire`,
  `DisasterForestFire`, `DisasterQuake`, `DisasterRoots`, `DisasterLandslide`,
  `DisasterWater`) paint it on every
  layer from the hills to the frame. `StageDisaster` is one that is under way,
  `StageHouses` the houses, whole or not.
- The [Studio](studio.md) plays it on screen.
  `ScreenplayEditor` is a text box of the web page in a browser, so a
  phone's own keyboard types Vietnamese, and a `TextEdit` elsewhere.
- `stage_movie.tscn` is the scene Movie Maker films.
- Depends on: [Screenplay](screenplay.md), `IdleTicks` (shared redraw steps),
  [Side rig](side_rig.md), [Beasts](beasts.md), `SkillFx`,
  [Audio](audio.md), [Voice](voice.md).

## Behaviour

- Time comes only from `StageView.advance(delta)`, so a film drawn slower
  than real time is the same as the preview. Fades go through
  `StageFades`, never the tree.
- `Screenplay.PACES` says how a film is acted: how fast clips play beside the
  speed they were drawn at (the preview pages' "Thường"), and how long nothing
  new begins after an action. `nhanh` is the drawn speed without a rest. What
  a clip sets off is timed with it; walking, running, voices, effects and
  whatever flies keep their own speed. A `Chờ` right after an action counts
  from its end, so it can be shorter than the rest. What starts with `+`, and
  how a blow is taken, wait for nothing.
- Steps of a fight that follow one another (blows, guards, dodges, ways to be
  struck, and runs, rage, effects or changes of face between them) are one
  `StageFight`: they overlap instead of waiting for one another and for the
  rest. A blow is
  broken off once its clip is back in place, before the weapon is put away
  (`SideMoves.Move.guard_sec`); only the last is shown to its end. Whoever
  strikes, blocks or dodges in it stands on guard meanwhile, and the camera
  keeps everyone in it. A dodge or a roll after a blow, by its target, is in
  time for it: the blow misses, and later ones of the same move meet a guard
  (`ScreenplayCue.missed_until`). So is a guard, unless the next step strikes
  whoever holds it: then it is for that one. A line without `+`, a `Chờ` and
  any other action end the fight.
- A melee action runs up to its target, lands its blows at `impacts` (one
  or several) and steps back; ranged ones stay. How long an action takes,
  when it lands and how close it starts are the actor's own: the timeline
  asks `StageActions`, which asks `SideMoves` or `BeastCasting`. An animal
  that leaps at its target stays where it lands. Actions in
  `SideMoves.LASTING` (reading, writing, fanning, tea, reciting) go on until
  the next one, and so do a wound and grief; those of `LASTING_LOW` (reading,
  a meal, tea) also on the knees, on a bench or at a table. `quỳ` is both knees,
  `quỳ một gối` one; `ăn cơm` sits down at a table, `ăn` eats where one is. What flies from a ranged action
  is `StageActions.get_missile`: an arrow, a bolt of light or, from a mage's
  critical, a beam (`SideMoves.BEAMS`). Creeping (`act.sneak`) is a slow walk of its own gait.
  `đỡ` guards against the next blow only.
- Climbing (`Move.CLIMB`): `StageClimbs` says which prop an action climbs,
  where its actor begins and where they are afterwards. The timeline picks the
  nearest prop of that kind, or has one stand there from the scene's
  beginning, apart from others (`ScreenplayCue.brings_prop`). In a cellar the
  figure's shader leaves out what is under the rim (`StagePuppet.show_pit`),
  and the actor is gone until `act.climb_out`.
- Getting on a horse makes one actor of two and getting down two of one
  (`ScreenplayMounts`): the timeline puts the new performer into
  `ScreenplayCue.becomes`, and the view changes the bodies as the clip ends or
  begins. The horse left behind keeps its saddle.
- An action of `StageActions.STRUCK` right after a blow, by who it was aimed
  at, is how that blow is taken: it starts as the last blow lands, instead of
  the usual flinch (`ScreenplayCue.answer_id`). `trúng lưng` turns its actor
  away before the blow comes.
- `bị đánh văng` throws its actor back from who stands nearest (or from its
  target), at most `StageTimeline.THROWN`, never off the stage; it stays down
  until `đứng dậy`. Whoever rides cannot be thrown, kneel or collapse; an
  animal that is struck or wounded in any way flinches
  (`ScreenplayBeasts.get_own_action`).
- A painter is a pure function of its `FxShot`: the same second gives the
  same picture, forwards or after a seek. It draws in rig units (a person is
  100 tall) up to four layers, told apart by the method's name: `x_behind`
  the cast, `x` before it, `x_over` the whole frame, `x_grade` its colours.
  Each layer is one `ShapeCanvas`, so one draw call, and draws nothing when
  nothing plays.
- The preview page of the effects is the design: a painter must look like it
  at the same second. The page blends light by "screen"; `FxPen.glow` comes
  close with a paler colour (`FxPen.lit`), and `FxPen.haze` is for mist and
  shadow. The first form of an effect is the one on the page, only calmer:
  `StageEffect.scale` and `strength` size it and fade it so that the people
  in the shot stay readable. Tune those before touching a painter.
- An effect that comes back does not come back identical. `StageFx` counts
  how often each was played in the scene and gives the `FxShot` a `variant`;
  a painter picks its shape with `get_form(count)`, and `FxPen.rnd` shifts
  with it. The count starts from the scene's place in the script, so the same
  film always looks the same.
- `StageBlows` picks what a blow brings: `fx.slash` with a `FxShot.blow` (cut,
  the heavy end of a series, thrust) in the light of the striker's coat, then
  `fx.wound` for a blade or an arrow and `fx.hit` for the rest, moved to where
  the target's answer (`act.hit_face`...) says. Stone, wood, ghosts and demons
  bleed in a colour of their own.
- An effect sits at the feet of its character, on the crown (`is_on_head`) or
  at the end of what they carry (`is_on_carried`, `StagePuppet.get_carried_end`):
  `fx.thin_smoke` rises from there in threads that hide nobody, unlike the
  cloud of `fx.smoke`. Without a thing in their hands it rises at the chest.
- An effect takes a colour ("màu xanh"), a length ("trong 3 giây") and a
  place. One with `needs_actor()` (eyes, ashes, afterimages) is refused
  without a character.
- "Kiếm khí" is an action, `act.sword_wave`: the draw cut throws it at
  `launch_sec`, and it lands after the distance at 390 units a second.
  "Hiệu ứng: kiếm khí ở Lan" is the same action.
- Force comes out of the hand, and only a chant brings something down from
  the sky. "Tung chưởng" (`act.palm`) needs no weapon: at `launch_sec` it
  leaves the open palm (`StageActor.get_palm`) and lands after the distance.
  "Niệm phép" (`act.chant`) calls down `fx.heaven`, or the skill it names
  ("niệm mưa lửa vào Hùng"). The same skill without a chant ("tung mưa lửa")
  is thrown from the hand: `StageSkills.get_look` picks the path. `FxPalm`
  paints what flies (eight bodies), `FxHeaven` what falls (nine), in the light
  of the coat or, when the script names one, of an element
  (`ScreenplayCue.element_id`). `FxElement` holds an element's colours, trail
  and burst; `FxHeaven.OWN` what it sends down first.
- These are things in space, not signs: what flies to the target faces it, so
  its rings are narrow and `FxHand` shows its thickness; what lies on the
  ground or hangs in the sky is a flat oval, its far half painted by
  `heaven_behind`.
- The light of a cut hangs on the blade: `SideMotion.swing` keeps the way of
  the latest cut, `BladeSwing` brings it to the stage and `FxSlash` lays one of
  six forms along it. Only an effect that nobody strikes draws a crescent of
  its own. A move that paints in ink gets none.
- Changed eyes (`SideEyes`) stay until "mắt thường" or the next scene; the
  camera looks into them. Only the iris changes: nothing shines or burns
  around an eye. Animals keep their own.
- Marks of blows (`mark.*`, see `SideMark`) are cues like effects but nothing
  that plays: `StageView` gives the puppet all that the script has told of
  up to that line (`_show_marks`), also when it comes on in a later scene or the
  film is opened in the middle. They need a character and bring no mood.
  `mark.shed` turns growths into the skin under them, and each falls as an
  `fx.falling_growth` (`FxGrowth`) that lies there until the scene ends.
- An effect on a character brings a face (`StageEffect.mood`): a blow hurts,
  hearts make happy, a demon's eyes smirk, also in the close-up. It stays
  until the next line, action or effect with a face of its own. The other way
  round, a mood or an action that is all feeling brings its effect (`FxMoods`),
  as a quiet form (`StageFx.play_quiet`: a small vein, a drop of sweat, a few
  motes) rather than the comic sign a script asks for by name. Lines bring a
  feeling once per character and scene, and never within four seconds of the
  last one. "Hiệu ứng cảm xúc: tắt" turns all of it off.
- Dread (`fx.dread`, which a line in fear or a tremble brings) shows on the face
  itself: an effect with `StageEffect.dreads` turns it purple from the brow down,
  with lines hanging from the hair (`SideFace.dread`); eyes and brows stay clear.
  By turns a drop or shivers go with it, and from behind always shivers. It has no
  breath: from the front that was a cloud beside the head, and from the side smoke
  from nowhere. Fur and stone keep their colour.
- What sits on a face goes by `FxShot.frontness`, read at every painting, as the
  camera may cut meanwhile: a drop runs down the temple from the side, at a
  quarter and from the front, never over an eye, where it would be a tear.
- Anger shows on the face itself: an effect with `StageEffect.flushes` reddens
  it from the brow down (`SideFace.flush`) and lets it calm again. Fur, stone
  and animals only get the vein. Smoke is not a sign of anger here.
- A face stays until something changes it. The one of a blow, given
  or taken, passes: once the body is calm the face from before comes back
  (`StageActor.show_hurt`). A shout, a whisper, a laugh and a panic calm down
  when the line ends. `act.face` changes the face and nothing else; the body
  goes on with what it does and the camera comes closer.
- "hồi ức" is not a tint but a picture of its own (`memory.gdshader`, which
  `StageFrameFx` puts in place of `grade.gdshader`): the colours of an old
  photograph with a little of each coat's own left, lights that glow, a rim
  out of focus that dissolves into light, faint grain. It comes and goes
  through a wash of light (`FxFrame.memory_grade`, `veil`). The middle, where
  faces are, stays sharp. It reads blurred copies of the picture, which cost
  graphics time only while it plays. Keep the grain faint: at twice the
  strength the same film came out twice as large.
- "mực loang" and "lia nhanh" keep the frame covered while a scene that
  follows opens, and draw back over it.
- A layer of the backdrop is painted once for a place and an hour, into one mesh
  which its repeats on a long walk share, and kept until the place changes
  (`StageBackdrop._get_scenery`).
- What is filmed of a crowd is kept while the same film is opened again after
  a change, and forgotten when a film without those people opens
  (`StageCrowd.open_film`).
- Seen from the side, the ground runs from the cast's feet (y 0) back to
  `StageBrush.GROUND_TOP`, seen by an eye as high as `StageBrush.EYE_Y`:
  something on it at `y` is `get_size_at(y)` as large as beside the cast.
  `StageBackdrop` lifts the layers behind it by `LIFT`, so they are painted
  with their feet at y 0. The ground leans as the camera goes sideways
  (`get_ground_transform`): paint only flat things and small tufts on it, and
  whatever is tall on the near layer.
- A crowd stands all over that ground, in the lanes of `StageCrowd.LANES` and
  a little off them. The farther a lane, the smaller its people and the
  greyer and darker they are (`crowd_haze.gdshader`), except on a plain
  ground. A disaster gives each lane a cover (`add_covers`), where it paints
  the water its people stand in.
- A crowd is chance with a seed: everyone's walks, stops and gestures come
  from dice of their own and depend on the time alone, so a film and a jump
  into it show the same people at the same places. Named before anything else
  happened in a scene, they are there already; later, they walk in from the
  sides. They never take part: no lines, no blows, no camera.
- People, a herd and a flock may be there together, each with cues of its
  own. A cue that names nobody is for the people, or for the animals where
  there are no people. Animals mostly graze; herons are always in the air,
  all one way, so they can only fly by or away.
- A disaster is planned as its scene opens, so that the mountain which will
  fall stands there from the beginning. It grows for the time asked for (or
  its own) while the script goes on after a moment (`StageDisasters.table`),
  and stays until the scene ends or "lắng xuống", which leaves the damage. It
  shows the whole place once and makes the crowd run; the cast does only what
  the script says. Animals run off for good, and birds climb as they go.
- Roots kill. `StageRoots` draws the hollow tree, a root and the grip for all
  who need them: `DisasterRoots`, the prop, `FxRoots` (one of the cast) and
  `CrowdWalker` (one of the crowd), so `CLOSED_SEC`, `KILL_SEC` and
  `LOOSE_SEC` hold for everybody. `StageCrowd.doom` gives each grown walker
  an hour from its own dice; who is in sight then is held, falls and lies
  there until the scene ends. An effect with `kills_sec` does the same to a
  character (`StageView._show_dying`).
- A forest fire comes from one side through the undergrowth, up the trunks of
  the forest and into its leaves. Elsewhere bushes and grass burn.
- Water is one surface seen a little from above. Every layer paints the part
  of it before what stands there, so people and houses are in it, not behind
  it. It never rises above the shoulders of the smallest of the cast, but for
  the moment a tsunami breaks over everything.
- Whatever shakes moves backdrop, crowd and cast together; captions stay.
- The speaker's name is right above the first line of the subtitles and keeps
  its place; a second line goes below (`StageCaptions`).
- Leaving the camera alone: whoever speaks is framed closer, an action
  frames both sides, everyone else a wide shot. `Máy quay: tự động`
  returns to this.
- A camera cue holds its shot (`StageShots.film`): a kind of shot, an angle, a
  move. The stage itself stays flat. `StageLens.place` says where someone at
  `x` is seen and how large. From in front and behind (`is_along`) the
  stage's `x` runs into the picture and people stand in lanes beside each
  other. From above (`StagePuppet.pitch`) everyone, animals and riders too,
  is another drawing, never the side view squashed: see
  [Side rig](side_rig.md), "From above". From below the side view only grows
  towards the feet. The bodies turn with
  `SideMotion.view_aim`; animals and riders have no front, so the parser
  refuses those angles for them.
- Nobody who leaves is followed: the camera stays where they set off
  (`StageActor.get_mark_x`) and their way out is stretched past the edge of
  the picture (`walk_past`), in the same time. They look at nobody any more,
  nor does an arrival turn whoever leaves within 1.5 seconds of it
  (`ScreenplayCue.is_last`). A walk to more than 90 units from the middle with
  `biến mất` right after it counts as leaving too.
- A change of angle always cuts. A blow, a skill, a climb or something that flies is
  only right from the side: the camera cuts back there and films by itself.
- A long walk (`act.travel`, `act.travel_run`) takes the stage along:
  `cue.origin_x` is where its middle is by then, and spots, wings and `chỗ`
  count from there. The same walk again after a new shot goes on without a
  step lost (`goes_on`, `came_on`). A scene with one repeats its backdrop.
- `phông xanh`, `phông trắng` and `phông đen` are plain grounds without
  light, shade or scenery, to cut characters out in a video editor.
- Music goes down under a voice (bus `Voice`), the sound of a place half as
  far (`StageAudio.DUCK_DB`). Both go on where they were after a pause or a
  jump, and fade out with the ending.
- A stopped stage redraws nothing and releases the full frame rate.

### Intro and outro

A film may begin and end with a video made elsewhere (`Screenplay.intro_id`,
`outro_id`). `StageTimeline` puts the whole story after the intro
(`intro_seconds`) and the outro after the story's fade to black (`story_end`);
`total_seconds` counts both. While one is shown the stage below stands still.
Its sound is played as a voice, which is why it is stored 1.5 dB below the
loudness a film ends up with. In a frame of another shape it has black bars.

`StageClip` steps Godot's own video player by the stage's clock, so a film
made slowly has each picture once. Godot plays only Ogg Theora, and a jump
decodes from the picture before that is whole (every 16th).

A clip may have a video for each shape of film (`intro_falevon_wide.ogv`,
`_tall`, `_square`, after the ends of the `ratio.` ids) and one sound for all.
`StageClip.find_video` takes the one of the film's shape, else the one without
a shape. `intro.falevon` and `outro.falevon` name no story and no chapter, so
they fit every film; `intro.tenth_house_1` and its outro are chapter 1's.

The Android and web presets leave `Assets/Clips/` out, about 113 MB; there a
film starts with its first scene and ends with its last.

### Things done to things and to each other

`StageDeeds` says for an action on which frame of its clip a thing changes
owner, falls, opens or shuts, which thing is meant when the script names none, and
how near its actor has to stand (`Move.REACH`). `PropKeeper.prepare` puts what is
named into the hands when it is not there yet; `PropKeeper.do` is the moment
itself. `StageView` lets the other one answer (`StageActor.answer`) and lets go
of joined hands when one of the two does something else. A new action is a row in
`StageDeeds`, one in `StageActions`, its clip and its words.

`act.carry_back` puts the target on the actor's back (`StageActor.get_on`): they
share a place, a facing and a lane until `act.set_down`, or until who is carried
goes somewhere themselves. Who leaves takes along who is carried.

### Sitting down

`StageSeats` plans, with the timeline, who sits where. "ngồi", "ngồi vào bàn",
"ăn cơm", "uống trà" and "viết chữ" go to the nearest free side of a table that
stands within reach, "ngồi" to a stool as well, and a stool near by is drawn up.
Only what is missing for "ngồi vào bàn" and "ăn cơm" is brought; it stands there
from the scene's first frame and is used again by whoever sits down next. The
cue says it all (`seat_way`, `table_x`, `stool_x`, `brings`); `PropSeating`
shows it (see [Props](props.md)). Another action that sits is a row in
`StageSeats._REACH`.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `StageView.open(screenplay, voices := {})` | method | Ready at the beginning, stopped |
| `take_voices(voices) -> bool` | method | More voices for the open film, also while it plays: lines still to come are planned again with them, what has begun stays. False when some came too late; they are taken after a `rewind()` |
| `play()`, `pause()`, `rewind()` | methods | |
| `seek_scene(line_number)` | method | To the start of the scene that line of the script is in, stopped |
| `seek(to: float)` | method | To any moment, stopped: performs its scene that far without a sound |
| `start_seek(to, goes_on := false)`, `go_on_seeking(budget_msec) -> bool`, `is_seeking()`, `get_goal_time()` | methods | The same a little at a time, for a caller with frames to draw. All but the last 2 s (`SEEK_CARE_SEC`) are hurried (`StagePuppet.set_hurried`): people, places and the camera are as in a careful performance, hair and cloth settle in those last seconds. It is there only when the crowd is filmed too |
| `rest_painting(is_on)` | method | While nobody sees the stage: the cast and the crowd are not painted, the places are, which is seldom and takes long (`StagePicture.hold`) |
| `find_actor_at(point)`, `has_actor(name)`, `get_actor_x(name)`, `get_ground_x(point)`, `get_ground_point(x)`, `hold_actor(name, x)` | methods | For a hand on the picture: who is there, where the ground is, and holding somebody at a place while stopped |
| `is_seen_along()`, `show_side()`, `get_eyes_point(name)` | methods | Whether it is seen from before or behind, where nobody can be dragged; back to the side; where someone's eyes are in the picture |
| `show_poster()` | method | A still with the cast and the title; `rewind()` before playing |
| `advance(delta: float)` | method | Steps by hand (tests, films) |
| `time`, `timeline.total_seconds` | properties | Seconds |
| `finished` | signal | At the end, once |

## Filming

The app films by itself: see [Film export](film_export.md). On a server
without a screen:

```
python3 Tools/render_screenplay.py Screenplays/ke_giu_cua_ai.txt film.mp4
```

It fetches the missing voices (the key is `FALEMAG_TTS_KEY`), films with
Godot's Movie Maker and encodes H.264/AAC at about -16 LUFS. Movie Maker takes
its frame size from the project settings only, so the tool writes an
`override.cfg` for the run and removes it; do not run the app from the
same folder meanwhile. It draws twice as large and shrinks on the
graphics card (`StagePicture`), for smooth outlines; `--oversampling 1` is about three times faster, for a quick look. 45 s at
1080x1920 took about 4 minutes that way on 4 cores without a GPU. Needs Python 3, ffmpeg and, without a display, `xvfb-run`.

## How to extend

- An intro or outro: a word and an id like `intro.my_story_1` in the
  vocabulary's `intros` or `outros`, and `Assets/Clips/intro_my_story_1.ogv`
  (or `_wide`, `_tall`, `_square` before `.ogv`, all of one length) and
  `.ogg`, from an MP4 of 30 pictures a second at -16 LUFS:

  ```bash
  ffmpeg -i in.mp4 -an -c:v libtheora -q:v 7 -g 16 intro_my_story_1.ogv
  ffmpeg -i in.mp4 -vn -af volume=-1.5dB -c:a libvorbis -q:a 7 intro_my_story_1.ogg
  ```

  Below quality 7 dark colours come out wrong. Whole pictures more seldom than
  every 16th make the file no smaller.
| New | Where |
| --- | --- |
| Action | `StageActions.ACTIONS`, a clip in `SideMoves.CLIPS`; for animals see [Beasts](beasts.md) |
| Effect | a painter in one of the `Fx*` files, its entry in `StageEffects.table`, its sound in `StageAudio.EFFECT_SOUNDS` (none when it makes a character vanish) |
| Eyes | `SideEyes.KINDS`, an entry with `eyes_id` in `StageEffects.table` |
| Crowd | who: a row in `CrowdCasting.KINDS` (people) or `HERDS` (animals; any one animal is there already); what they do: a move in `CrowdWalker` |
| Disaster | a `DisasterPainter`, its entry in `StageDisasters.table`, a group in `StudioChoices.EFFECT_GROUPS` |
| Place | a `StagePlace` in `Scenes/Stage/Places/` registered in `StagePlaces.OWN` (and in `ROOFED` when it has a roof), a row in `StageGrounds.ROWS`, and its words in `vocabulary.tres`. The first twelve places are still painters in `StagePlaces.PAINTERS` |
| Prop | a painter and a row in `PropCatalog` (see [Props](props.md)) |
| Shot | `StageShots.TARGET_KINDS` and how `aim` frames it |
| Angle | a row in `StageLens.ANGLES` |
| Camera move | a row in `StageCameraMove.MOVES` |
| Time of day | `StageLight.TIMES` |
| Weather | a painter in `FxSky`, its entry in `StageEffects.table` |
| Mood | `SideMoodFaces.FACES`, its voice in `ScreenplayVoices`, a word in the vocabulary |
| Race | `SideCasting.RACES` and `RACE_COLORS` |

Then add its words to the vocabulary.

## Tests

`Tests/clip_test.gd`: intro and outro in text, JSON, plan and studio, each
picture and sound at its moment, jumps.

`Tests/screenplay_test.gd` (see [Screenplay](screenplay.md)),
`Tests/disaster_test.gd` (crowds and disasters), `Tests/prop_test.gd`,
`Tests/seating_test.gd`,
`Tests/side_rig_test.gd` and `Tests/beast_test.gd`. `Tests/camera_test.gd`:
every angle with every move, every shot in three frames, long walks, and what a
blow or a new scene does to an angle.

## Known limits

- Modern clothes are cut for grown women and slender men; the parser says so
  when anyone else is given them (`ScreenplayDresses.find_problem`).
- The first time a crowd appears or runs while the film plays, its pictures are
  filmed: the preview may drop to about 15 frames a second for a second. A film
  does not show it, and on the way to a moment they are filmed a few at a time
  (`StageCrowd.film_shown`).
- A disaster changes the houses, not the other scenery: trees, gates and halls
  stay as they are.
- Crowds are seen from the side only: they are not shown while the camera looks
  along the stage or from above. A disaster brings such a camera back to the side.
- Seen from high up or from the ground, characters are the side figure made
  shorter: neither the tops of their heads nor their soles are drawn.
- Effects are drawn for the side view. Along the road they stand where their
  character stands; those that fly bring the camera back to the side.
- Characters stand on one line; there are no vehicles but the horse.
