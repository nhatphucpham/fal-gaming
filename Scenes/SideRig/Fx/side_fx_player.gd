class_name SideFxPlayer
extends RefCounted
## The effects around one side-view figure: starts what the clip's keys ask
## for as their frames pass, ages it and paints it behind or before the
## figure. SideMotion steps it, SideFigure paints it.
## [codeblock]
## player.start(keys.get_cues(from, to), motion.frame, motion.travel, motion.reach)
## player.step(motion.trail, 0.5)
## player.paint(canvas, motion, false)
## [/codeblock]

const INK: StringName = &"ink"
const BURST: StringName = &"burst"
const GATHER: StringName = &"gravity"
## Flames gather with it instead of stones.
const TIGER: StringName = &"tiger_shadow"
const CHARGE: StringName = &"charge"
const TRACE: StringName = &"trace"
## Lies along the blade and goes with it.
const AURA: StringName = &"aura"
const BLOW: StringName = &"blow"
## A fist's effects are this far past the hand.
const _PAST_HAND: float = 5.0
## Kinds that belong to the weapon, not to the ground beside the body.
const _AT_JOINTS: Dictionary[StringName, int] = {&"click": SideRig.MOUTH, &"clang": SideRig.HA_B, &"pierce": SideRig.TIP, &"glint": SideRig.TIP, &"steam": SideRig.HA}

## Kinds that belong to the light of a torch, wand or staff.
const _AT_LIGHT: Array[StringName] = [&"flash", CHARGE, TRACE, &"rune", &"embers"]

var ink: SideInk
## Where the space of the figure lies on the canvas.
var base := Transform2D()

var _effects: Array[SideFx] = []


func is_busy() -> bool:
	return ink != null or not _effects.is_empty()


func clear() -> void:
	ink = null
	_effects.clear()


## The clip was left before the sword clicked home: nothing hangs on.
func drop_ink() -> void:
	if ink != null and ink.burst_age < 0.0:
		ink = null


func start(cues: Array[SideKeys.Cue], frame: SideFrame, travel: float, reach: float) -> void:
	for cue: SideKeys.Cue in cues:
		if cue.kind == INK:
			ink = SideInk.new(travel)
		elif cue.kind == BURST:
			if ink != null:
				ink.burst()
			_add(&"click", cue, frame, travel, reach)
		elif SideFx.has_kind(cue.kind):
			_add(cue.kind, cue, frame, travel, reach)


func _add(kind: StringName, cue: SideKeys.Cue, frame: SideFrame, travel: float, reach: float) -> void:
	var x := frame.at[SideRig.TIP].x if cue.is_thrown else cue.body_x * reach
	# Dust lies on the ground around the body: seen from the front, before or
	# behind it.
	var offset := cue.offset * Vector2(frame.cosine, 1.0) if kind == &"dust" else cue.offset
	var fx := SideFx.new(kind, Vector2(x, 0.0) + offset)
	fx.travel = travel
	fx.towards = cue.towards
	fx.size = cue.size
	fx.seed_number = roundi(cue.frame)
	if _AT_JOINTS.has(kind):
		fx.at = frame.at[_AT_JOINTS[kind]] + cue.offset
	if kind == &"pierce":
		fx.angle = (frame.at[SideRig.TIP] - frame.at[SideRig.HA]).angle()
	elif _AT_LIGHT.has(kind):
		fx.at = frame.at[SideShaft.get_head(frame.pose.v)] + cue.offset
	elif kind == &"stomp":
		var feet := Vector2(frame.at[SideRig.AN].x, frame.at[SideRig.AN_B].x)
		fx.at = Vector2(maxf(feet.x, feet.y) + 3.0, 0.0)
		fx.other_foot = minf(feet.x, feet.y) - fx.at.x
	elif kind == BLOW:
		_place_blow(fx, cue, frame)
	_effects.append(fx)


# At the fist, or at the point of a spear.
func _place_blow(fx: SideFx, cue: SideKeys.Cue, frame: SideFrame) -> void:
	var is_spear := frame.pose.v[SidePose.HOLD] > 0.0 or frame.is_weapon_free
	var from := frame.at[SideRig.BUTT if is_spear else SideRig.WR + cue.side]
	var end := frame.at[SideRig.TIP if is_spear else SideRig.HA + cue.side]
	var way := (end - from).normalized()
	fx.angle = way.angle()
	fx.at = end + way * (-_PAST_HAND if is_spear else _PAST_HAND)


## How bright magic makes the light it comes from, 0..1.
func get_power() -> float:
	const FADE_FRAMES: float = 16.0
	var power := 0.0
	for fx: SideFx in _effects:
		if fx.kind == CHARGE:
			power = maxf(power, fx.age / fx.size if fx.age < fx.size else 0.0)
		elif fx.kind == &"flash":
			power = maxf(power, 1.0 - fx.age / FADE_FRAMES)
	return power


func step(trail: Array[SideMotion.TrailPoint], frames: float, travel: float) -> void:
	for index: int in range(_effects.size() - 1, -1, -1):
		_effects[index].age += frames
		_follow_light(_effects[index], trail[-1].tip + Vector2(travel, 0.0))
		if _effects[index].kind == AURA:
			_effects[index].at = Vector2(travel - _effects[index].travel, 0.0)
			_effects[index].path = PackedVector2Array([trail[-1].middle, trail[-1].tip])
		if _effects[index].is_over():
			_effects.remove_at(index)
	if ink != null:
		ink.follow(trail, frames)
		if ink.is_over():
			ink = null


# `light`: where it is on the ground the figure walks on.
func _follow_light(fx: SideFx, light: Vector2) -> void:
	var place := light - Vector2(fx.travel, 0.0)
	if fx.kind == CHARGE:
		fx.at = place
	elif fx.kind == TRACE and fx.age <= SideMagicFx.TRACE_FRAMES:
		fx.path.append(place - fx.at)


func paint(canvas: ShapeCanvas, motion: SideMotion, is_front: bool) -> void:
	if ink != null:
		canvas.transform = base * Transform2D(0.0, Vector2(ink.travel - motion.travel, 0.0))
		if is_front:
			ink.paint_drops(canvas)
		else:
			ink.paint_strokes(canvas)
	for fx: SideFx in _effects:
		canvas.transform = base * Transform2D(0.0, fx.at + Vector2(fx.travel - motion.travel, 0.0))
		SideFx.paint(canvas, fx, is_front)
		if is_front and fx.kind == GATHER and fx.towards != 0.0 and fx.age < fx.size + 5.0:
			canvas.transform = base
			var point := _get_gathering_point(motion.frame)
			if _effects.any(func(other: SideFx) -> bool: return other.kind == TIGER):
				SideTigerFx.paint_gather(canvas, point, fx.age, fx.size)
			else:
				SideStoneFx.paint_gather(canvas, point, fx.age, fx.size)
	canvas.transform = Transform2D()


static func _get_gathering_point(frame: SideFrame) -> Vector2:
	if frame.pose.v[SidePose.HOLD] > 0.0 or frame.is_weapon_free:
		return frame.at[SideRig.TIP].lerp(frame.at[SideRig.BUTT], 0.09)
	return frame.at[SideRig.HA]
