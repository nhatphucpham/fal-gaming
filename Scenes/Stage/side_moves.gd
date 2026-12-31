class_name SideMoves
extends RefCounted
## What each action of a screenplay is on the side rig: its clip, how long
## that takes, when its blows land and from how far they are struck. One
## table, so a new action is one entry here and one clip; what depends on
## the weapon is SideWeapon's.
## [codeblock]
## var move := SideMoves.find(&"act.combo", weapon, body)
## motion.play(move.clip_id)
## [/codeblock]

const SHOOT: StringName = &"act.shoot"
const SWORD_WAVE: StringName = &"act.sword_wave"
## Force out of the open palms, without a weapon.
const PALM: StringName = &"act.palm"
## Calls something down from the sky.
const CHANT: StringName = &"act.chant"
## What it lets go is the stage's to fly; a thrown spear is the rig's.
## The stage flies the arrow or the light of these.
const MISSILES: Array[StringName] = [
	&"clip.shoot", &"clip.shoots", &"clip.shoot_far", &"clip.staff_bolt", &"clip.staff_bolts", &"clip.staff_critical",
	&"clip.wand_bolt", &"clip.wand_bolts", &"clip.wand_critical",
]
## Of these it is a whole beam, not a bolt.
const BEAMS: Array[StringName] = [&"clip.staff_critical", &"clip.wand_critical"]
## Clip by action. Fights name none here: every weapon has its own.
const CLIPS: Dictionary[StringName, StringName] = {
	&"act.attack": &"", &"act.combo": &"", &"act.critical": &"", &"act.block": &"", &"act.dodge": &"", &"act.raise": &"", &"act.sword_wave": &"",
	&"act.bash": &"", &"act.stab": &"", &"act.parry": &"", &"act.brace": &"",
	&"act.palm": &"clip.palm", &"act.chant": &"clip.chant",
	&"act.shoot": &"clip.shoot", &"act.roll": &"clip.roll",
	&"act.hit": &"clip.hit", &"act.fall": &"clip.fall", &"act.die": &"clip.die", &"act.rise": &"clip.rise", &"act.kneel": &"clip.kneel", &"act.kneel_both": &"clip.kneel_both", &"act.lie": &"clip.lie", &"act.gather": &"clip.gather",
	&"act.bow": &"clip.bow", &"act.nod": &"clip.nod", &"act.shake_head": &"clip.shake_head", &"act.point": &"clip.point",
	&"act.cheer": &"clip.cheer", &"act.laugh": &"clip.laugh", &"act.cry": &"clip.cry",
	&"act.rage": &"clip.rage", &"act.tremble": &"clip.tremble", &"act.think": &"clip.think", &"act.jump": &"clip.jump",
	&"act.read": &"clip.read", &"act.read_letter": &"clip.read_letter", &"act.write": &"clip.write", &"act.fan": &"clip.fan", &"act.drink": &"clip.drink", &"act.recite": &"clip.recite",
	&"act.shy": &"clip.shy", &"act.look": &"clip.look", &"act.turn_back": &"clip.turn_back", &"act.turn_front": &"clip.turn_side", &"act.face_us": &"clip.turn_us",
	&"act.turn_left": &"clip.turn_side", &"act.turn_right": &"clip.turn_side",
	&"act.wave": &"clip.child_wave", &"act.clap": &"clip.child_clap", &"act.hop": &"clip.child_hop", &"act.spin": &"clip.child_spin",
	&"act.sulk": &"clip.child_sulk", &"act.trip": &"clip.child_trip", &"act.hide": &"clip.child_hide", &"act.draw": &"clip.child_draw",
	&"act.pinwheel": &"clip.child_pinwheel",
	&"act.hungry": &"clip.hungry", &"act.thirsty": &"clip.thirsty", &"act.cough": &"clip.cough", &"act.shiver": &"clip.shiver", &"act.beg": &"clip.beg", &"act.eat": &"clip.eat", &"act.dine": &"clip.dine",
	&"act.huddle": &"clip.huddle", &"act.plead": &"clip.plead", &"act.faint": &"clip.faint", &"act.thank": &"clip.thank",
	&"act.sit": &"clip.sit", &"act.sit_table": &"clip.sit_table", &"act.tell": &"clip.tell", &"act.chew": &"clip.chew", &"act.thread": &"clip.thread",
	&"act.back_ache": &"clip.pound_back", &"act.call": &"clip.call", &"act.pray": &"clip.pray",
	&"act.hit_face": &"clip.hit_face", &"act.hit_belly": &"clip.hit_belly", &"act.hit_back": &"clip.hit_back", &"act.knocked_back": &"clip.knocked_back", &"act.wounded": &"clip.wounded",
	&"act.shock": &"clip.shock", &"act.gasp": &"clip.gasp", &"act.collapse": &"clip.collapse",
	&"act.grieve": &"clip.grieve", &"act.clutch_head": &"clip.clutch_head", &"act.wail": &"clip.wail",
	&"act.stroke_beard": &"clip.stroke_beard", &"act.scold": &"clip.scold", &"act.sweep": &"clip.sweep",
	&"act.climb_on": &"clip.climb_on", &"act.climb_over": &"clip.climb_over", &"act.climb_down": &"clip.climb_down", &"act.climb_out": &"clip.climb_out",
	&"act.mount": &"clip.mount", &"act.dismount": &"clip.dismount",
	&"act.tear": &"clip.tear", &"act.tear_out": &"clip.tear_out", &"act.fold": &"clip.fold", &"act.give": &"clip.give", &"act.receive": &"clip.receive", &"act.take": &"clip.take", &"act.pick_up": &"clip.pick_up", &"act.put_down": &"clip.put_down", &"act.put_away": &"clip.put_away",
	&"act.take_out": &"clip.take_out", &"act.pry": &"clip.pry", &"act.knock_over": &"clip.knock_over", &"act.trace": &"clip.trace", &"act.touch_temple": &"clip.touch_temple", &"act.hold_hands": &"clip.hold_hands", &"act.close_door": &"clip.close_door", &"act.knock": &"clip.knock", &"act.pound": &"clip.pound",
	&"act.rope_down": &"clip.rope_down", &"act.rope_hang": &"clip.rope_hang", &"act.cut_rope": &"clip.cut_rope", &"act.climb_rock": &"clip.climb_rock", &"act.cling": &"clip.cling", &"act.dragged": &"clip.dragged", &"act.root_dragged": &"clip.root_dragged",
	&"act.carry_back": &"clip.carry_up", &"act.carrying": &"clip.carry", &"act.set_down": &"clip.carry_down", &"act.hit_leg": &"clip.hit_leg", &"act.lifted": &"clip.lifted", &"act.bandage": &"clip.bandage",
	&"act.slam": &"clip.rage", &"act.sweep_staff": &"clip.rage", &"act.rune": &"clip.point", &"act.light": &"clip.point",
}
## What a harmless body (SideBody.is_harmless) does instead of a fight: no
## weapon, no blow. Scripts that ask for one are turned down earlier, by
## ScreenplayParser.
const CALM: Dictionary[StringName, StringName] = {
	&"act.attack": &"clip.rage", &"act.combo": &"clip.rage", &"act.critical": &"clip.rage", &"act.sword_wave": &"clip.rage", &"act.shoot": &"clip.point",
	&"act.block": &"clip.tremble", &"act.dodge": &"clip.tremble", &"act.raise": &"clip.cheer",
	&"act.hit_face": &"clip.shock", &"act.hit_belly": &"clip.shock", &"act.hit_back": &"clip.shock", &"act.knocked_back": &"clip.child_trip", &"act.wounded": &"clip.collapse",
	&"act.bash": &"clip.rage", &"act.stab": &"clip.rage", &"act.parry": &"clip.tremble", &"act.brace": &"clip.tremble",
	&"act.slam": &"clip.rage", &"act.sweep_staff": &"clip.rage", &"act.palm": &"clip.rage", &"act.chant": &"clip.pray",
	&"act.mount": &"clip.climb_on", &"act.dismount": &"clip.climb_off",
}
## How far a clip goes ahead to strike, and how far short of the target:
## its way is stretched so that blows land at any distance. In rig units.
const LUNGES: Dictionary[StringName, Vector2] = {
	&"clip.cut": Vector2(86.0, 48.0), &"clip.combo": Vector2(86.0, 48.0), &"clip.critical": Vector2(134.0, 0.0),
	&"clip.blade_cut": Vector2(72.0, 62.0), &"clip.blade_combo": Vector2(74.0, 60.0), &"clip.blade_critical": Vector2(122.0, 0.0), &"clip.lead_critical": Vector2(122.0, 0.0),
	&"clip.strike": Vector2(60.0, 38.0), &"clip.strikes": Vector2(60.0, 38.0),
	&"clip.punch": Vector2(60.0, 44.0), &"clip.punches": Vector2(74.0, 44.0), &"clip.fist_critical": Vector2(78.0, 44.0),
	&"clip.spear_thrust": Vector2(27.0, 124.0), &"clip.spear_thrusts": Vector2(32.0, 124.0), &"clip.spear_critical": Vector2(26.0, 124.0),
	&"clip.spear_throw": Vector2(82.0, 82.0),
	&"clip.cane_tap": Vector2(30.0, 60.0), &"clip.cane_beat": Vector2(30.0, 60.0), &"clip.cane_critical": Vector2(40.0, 62.0),
	&"clip.torch_strike": Vector2(24.0, 62.0), &"clip.torch_sweeps": Vector2(16.0, 60.0), &"clip.torch_critical": Vector2(40.0, 34.0),
}
## Clips that are never stretched: the figure goes up to its target first
## (SideMotion.approach). Where the middle one of its blows is struck, and
## how far short of the target. In rig units.
const APPROACHES: Dictionary[StringName, Vector2] = {
	&"clip.shield_cut": Vector2(24.0, 70.0), &"clip.shield_cuts": Vector2(23.0, 70.0), &"clip.shield_critical": Vector2(48.0, 34.0),
	&"clip.shield_bash": Vector2(48.0, 34.0), &"clip.shield_stabs": Vector2(23.0, 70.0),
	&"clip.shield_spear_thrust": Vector2(26.0, 100.0), &"clip.shield_spear_thrusts": Vector2(26.0, 100.0), &"clip.shield_spear_critical": Vector2(48.0, 34.0),
	&"clip.shield_spear_bash": Vector2(48.0, 34.0), &"clip.shield_spear_stabs": Vector2(23.0, 100.0),
}
## Clips that take blows on a shield, whatever strikes meanwhile, and end in
## a guard, which then lasts.
const GUARDED: Array[StringName] = [&"clip.shield_parry", &"clip.shield_brace", &"clip.shield_spear_parry", &"clip.shield_spear_brace"]
## Clips that go past the target or far from their place, and how far.
const FAR: Dictionary[StringName, float] = {&"clip.critical": 216.0, &"clip.blade_critical": 176.0, &"clip.lead_critical": 176.0, &"clip.fist_critical": 268.0, &"clip.roll": 96.0}
## Loops an action settles into are shown at least this long.
const LOOP_SEC: Dictionary[StringName, float] = {
	&"clip.guard": 1.0, &"clip.blade_guard": 1.0, &"clip.guard_bare": 0.8, &"clip.guard_fists": 0.9, &"clip.spear_guard": 0.9, &"clip.cane_guard": 0.9, &"clip.shield_guard": 0.9, &"clip.shield_spear_guard": 0.9,
	&"clip.torch_guard": 0.9, &"clip.wand_guard": 1.0, &"clip.staff_guard": 1.0, &"clip.shy": 3.2,
	&"clip.read": 3.4, &"clip.read_letter": 3.6, &"clip.dine": 6.6, &"clip.fan": 3.0, &"clip.drink": 4.6, &"clip.recite": 3.6,
	&"clip.child_read": 3.4, &"clip.child_fan": 3.0, &"clip.huddle": 3.0,
	&"clip.wounded": 2.6, &"clip.collapse": 3.2, &"clip.grieve": 2.4, &"clip.clutch_head": 2.4, &"clip.wail": 4.4,
	&"clip.hungry": 4.0, &"clip.thirsty": 5.0, &"clip.faint": 3.6,
	&"clip.hold_hands": 2.6, &"clip.rope_hang": 3.0, &"clip.climb_rock": 3.4, &"clip.cling": 3.4, &"clip.lifted": 2.6,
}
## Loops that go on, whatever is said meanwhile, until the next action.
const LASTING: Array[StringName] = [&"clip.read", &"clip.read_letter", &"clip.fan", &"clip.drink", &"clip.recite", &"clip.child_read", &"clip.child_fan", &"clip.huddle", &"clip.collapse", &"clip.grieve", &"clip.clutch_head", &"clip.wail", &"clip.hungry", &"clip.thirsty", &"clip.hold_hands", &"clip.rope_hang", &"clip.climb_rock", &"clip.cling", &"clip.lifted"]
## Of these, the ones that go on low down as well: with a book, at a meal.
const LASTING_LOW: Array[StringName] = [&"clip.read", &"clip.child_read", &"clip.read_letter", &"clip.dine", &"clip.eat_table", &"clip.eat_bowl", &"clip.table_drink"]
## How long some clips' last pose is held before the next cue.
const HOLD_SEC: Dictionary[StringName, float] = {
	&"clip.fall": 0.6, &"clip.die": 0.6, &"clip.kneel": 0.5, &"clip.kneel_both": 0.4, &"clip.sit_table": 0.3, &"clip.lie": 0.4, &"clip.gather": 0.7, &"clip.turn_back": 0.4, &"clip.turn_us": 0.4, &"clip.turn_side": 0.3, &"clip.sit": 0.3, &"clip.knocked_back": 0.4, &"clip.cut_rope": 0.4, &"clip.dragged": 0.3, &"clip.root_dragged": 0.3, &"clip.bandage": 0.3,
}
## Clips that look right turned to us or from us; others turn sideways first,
## see `keeps_facing`.
const FACING_CLIPS: Array[StringName] = [
	&"clip.stand_facing", &"clip.shy", &"clip.nod", &"clip.shake_head", &"clip.bow", &"clip.scholar_bow", &"clip.look",
	&"clip.turn_back", &"clip.turn_us", &"clip.turn_side", &"clip.shield_guard", &"clip.shield_spear_guard",
	&"clip.child_stand_facing", &"clip.child_bow", &"clip.child_wave", &"clip.child_spin",
	&"clip.pray",
]
## Clips one who has turned to us makes to us; with their back to us they
## turn sideways. Fights and climbs go along the picture.
const TO_US_CLIPS: Array[StringName] = [
	&"clip.cheer", &"clip.laugh", &"clip.cry", &"clip.rage", &"clip.tremble", &"clip.cower", &"clip.think", &"clip.jump", &"clip.kneel", &"clip.kneel_both", &"clip.rise", &"clip.point", &"clip.call", &"clip.scold",
	&"clip.fall", &"clip.die", &"clip.faint", &"clip.faint_lying", &"clip.wounded", &"clip.collapse", &"clip.huddle", &"clip.plead", &"clip.wail", &"clip.thank", &"clip.beg", &"clip.hungry", &"clip.thirsty", &"clip.cough", &"clip.shiver", &"clip.shock", &"clip.gasp", &"clip.grieve", &"clip.clutch_head",
	&"clip.lie", &"clip.lying", &"clip.sit", &"clip.seated", &"clip.get_up", &"clip.sit_table", &"clip.at_table", &"clip.leave_table", &"clip.eat", &"clip.eat_bowl", &"clip.eat_table", &"clip.dine", &"clip.table_drink", &"clip.drink",
	&"clip.tell", &"clip.chew", &"clip.thread", &"clip.stroke_beard", &"clip.pound_back", &"clip.sweep", &"clip.read", &"clip.read_letter", &"clip.write", &"clip.recite",
	&"clip.scholar_laugh", &"clip.scholar_cry", &"clip.scholar_think", &"clip.scholar_rage", &"clip.elder_laugh", &"clip.elder_cry", &"clip.elder_cough", &"clip.elder_drink",
	&"clip.stout_laugh", &"clip.stout_rage", &"clip.stout_cheer", &"clip.child_clap", &"clip.child_cheer", &"clip.child_laugh", &"clip.child_cry", &"clip.child_hop", &"clip.child_jump", &"clip.child_sulk",
	&"clip.child_trip", &"clip.child_hide", &"clip.child_pinwheel", &"clip.child_read",
	&"clip.tear", &"clip.fold", &"clip.put_away", &"clip.take_out", &"clip.touch_temple", &"clip.bandage",
]
## Of these, the ones made to the target of the cue where it has one.
const AIMED_CLIPS: Array[StringName] = [&"clip.point", &"clip.call", &"clip.scold", &"clip.plead", &"clip.thank", &"clip.beg", &"clip.rage", &"clip.scholar_rage", &"clip.stout_rage"]


class Move:
	extends RefCounted
	var clip_id: StringName
	var seconds: float
	## When blows land, from the clip's start.
	var impacts := PackedFloat32Array()
	## When it can be broken off for a guard: after its last blow, before the
	## weapon is put away; and when the figure is back in its place then.
	var guard_sec: float
	var home_sec: float


static func has_move(action_id: StringName) -> bool:
	return CLIPS.has(action_id)


## Whether one who has turned by `aim` degrees (90 to us, -90 from us) stays
## so for a clip; `has_target`: it is done to somebody beside them.
static func keeps_facing(clip_id: StringName, aim: float, has_target: bool = false) -> bool:
	if FACING_CLIPS.has(clip_id):
		return true
	return aim > 0.0 and TO_US_CLIPS.has(clip_id) and not (has_target and AIMED_CLIPS.has(clip_id))


static func find(action_id: StringName, weapon: SideWeapon, body: SideBody) -> Move:
	var move := Move.new()
	var id := CLIPS[action_id]
	if body.is_harmless:
		weapon = SideWeapon.get_weapon(SideLook.Weapon.NONE)
	if body.is_harmless and CALM.has(action_id):
		id = CALM[action_id]
	elif id == &"" or weapon.clips.has(action_id):
		id = action_id
	if id == SWORD_WAVE and not weapon.clips.has(id):
		# Whatever else it holds sends it with an ordinary blow.
		id = &"act.attack"
	move.clip_id = weapon.get_clip(id, body)
	move.seconds = LOOP_SEC[move.clip_id] if LOOP_SEC.has(move.clip_id) else SideClips.get_frames(move.clip_id) / SideMotion.CLIP_FPS + HOLD_SEC.get(move.clip_id, 0.0)
	for frame: int in SideClips.get_hits(move.clip_id):
		move.impacts.append(frame / SideMotion.CLIP_FPS + (StageActions.FLIGHT_SEC if MISSILES.has(move.clip_id) else 0.0))
	var open := SideClips.get_open_frame(move.clip_id)
	move.guard_sec = minf(open.x / SideMotion.CLIP_FPS, move.seconds)
	move.home_sec = minf(move.guard_sec + open.y / SideMotion.CLIP_FPS, move.seconds)
	return move


## How much of its own way ahead a clip takes to strike something `distance`
## rig units away; below 0 there is nothing to strike.
static func get_reach(clip_id: StringName, distance: float) -> float:
	if distance < 0.0 or not LUNGES.has(clip_id):
		return 1.0
	return maxf((distance - LUNGES[clip_id].y) / LUNGES[clip_id].x, 0.1)


## How far to go before the clip itself, to strike something `distance` rig
## units away; never further back than the clip goes ahead.
static func get_approach(clip_id: StringName, distance: float, body: SideBody) -> float:
	if distance < 0.0 or not APPROACHES.has(clip_id):
		return 0.0
	var own := APPROACHES[clip_id].x * body.way_scale
	return maxf(distance - APPROACHES[clip_id].y - own, -own)
