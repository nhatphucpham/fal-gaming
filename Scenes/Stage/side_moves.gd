class_name SideMoves
extends RefCounted
## What each action of a screenplay is on the side rig: its clip, how long
## that takes, when its blows land and from how far they are struck. One
## table, so a new action is one entry here and one clip.
## [codeblock]
## var move := SideMoves.find(&"act.combo", true)
## motion.play(move.clip_id)
## [/codeblock]

const SHOOT: StringName = &"act.shoot"
## Clip by action; a second one is for a figure without a sword.
const CLIPS: Dictionary[StringName, Array] = {
	&"act.attack": [&"clip.cut", &"clip.strike"], &"act.combo": [&"clip.combo", &"clip.strikes"], &"act.critical": [&"clip.critical", &"clip.strikes"],
	&"act.shoot": [&"clip.shoot"], &"act.block": [&"clip.guard", &"clip.guard_bare"], &"act.dodge": [&"clip.dodge"], &"act.roll": [&"clip.roll"],
	&"act.hit": [&"clip.hit"], &"act.fall": [&"clip.fall"], &"act.rise": [&"clip.rise"], &"act.kneel": [&"clip.kneel"], &"act.gather": [&"clip.gather"],
	&"act.bow": [&"clip.bow"], &"act.nod": [&"clip.nod"], &"act.shake_head": [&"clip.shake_head"], &"act.point": [&"clip.point"],
	&"act.raise": [&"clip.raise", &"clip.cheer"], &"act.cheer": [&"clip.cheer"], &"act.laugh": [&"clip.laugh"], &"act.cry": [&"clip.cry"],
	&"act.rage": [&"clip.rage"], &"act.tremble": [&"clip.tremble"], &"act.think": [&"clip.think"], &"act.jump": [&"clip.jump"],
	&"act.shy": [&"clip.shy"], &"act.look": [&"clip.look"], &"act.turn_back": [&"clip.turn_back"], &"act.turn_front": [&"clip.turn_side"], &"act.face_us": [&"clip.turn_us"],
}
## How far a clip goes ahead to strike, and how far short of the target:
## its way is stretched so that blows land at any distance. In rig units.
const LUNGES: Dictionary[StringName, Vector2] = {
	&"clip.cut": Vector2(86.0, 48.0), &"clip.combo": Vector2(86.0, 48.0), &"clip.critical": Vector2(134.0, 0.0),
	&"clip.strike": Vector2(60.0, 38.0), &"clip.strikes": Vector2(60.0, 38.0),
}
## Clips that go past the target or far from their place, and how far.
const FAR: Dictionary[StringName, float] = {&"clip.critical": 216.0, &"clip.roll": 96.0}
## Where fights are made to start from, in rig units.
const SWORD_GAP: float = SideClips.TARGET_X
const BARE_GAP: float = 100.0
## Loops an action settles into are shown at least this long.
const LOOP_SEC: Dictionary[StringName, float] = {&"clip.guard": 1.0, &"clip.guard_bare": 0.8, &"clip.shy": 3.2}
## How long some clips' last pose is held before the next cue.
const HOLD_SEC: Dictionary[StringName, float] = {
	&"clip.fall": 0.6, &"clip.kneel": 0.5, &"clip.gather": 0.7, &"clip.turn_back": 0.4, &"clip.turn_us": 0.4, &"clip.turn_side": 0.3,
}
## Clips that look right turned to or from us; others turn sideways first.
const FACING_CLIPS: Array[StringName] = [
	&"clip.stand_facing", &"clip.shy", &"clip.nod", &"clip.shake_head", &"clip.bow", &"clip.look",
	&"clip.turn_back", &"clip.turn_us", &"clip.turn_side",
]


class Move:
	extends RefCounted
	var clip_id: StringName
	var seconds: float
	## When blows land, from the clip's start.
	var impacts := PackedFloat32Array()


static func has_move(action_id: StringName) -> bool:
	return CLIPS.has(action_id)


static func find(action_id: StringName, has_sword: bool) -> Move:
	var move := Move.new()
	var clips := CLIPS[action_id]
	move.clip_id = clips[0] if has_sword or clips.size() == 1 else clips[1]
	move.seconds = LOOP_SEC[move.clip_id] if LOOP_SEC.has(move.clip_id) else SideClips.get_frames(move.clip_id) / SideMotion.CLIP_FPS + HOLD_SEC.get(move.clip_id, 0.0)
	for frame: int in SideClips.HITS.get(move.clip_id, []):
		move.impacts.append(frame / SideMotion.CLIP_FPS + (StageActions.FLIGHT_SEC if action_id == SHOOT else 0.0))
	return move


## How much of its own way ahead a clip takes to strike something `distance`
## rig units away; below 0 there is nothing to strike.
static func get_reach(clip_id: StringName, distance: float) -> float:
	if distance < 0.0 or not LUNGES.has(clip_id):
		return 1.0
	return maxf((distance - LUNGES[clip_id].y) / LUNGES[clip_id].x, 0.1)
