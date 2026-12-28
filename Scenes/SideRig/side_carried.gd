class_name SideCarried
extends RefCounted
## A prop of the store (PropCatalog) that a figure carries: in a hand, in
## its arms or on its back. SideMotion bends the arms round it, the painters
## show it in its place between body and arms. A hand that holds a weapon is
## not free, so the other one takes the prop.
## [codeblock]
## figure.carry(SideCarried.new(&"prop.lute"))
## [/codeblock]

const FREE_PER_SEC: float = 4.0
const USE_PER_SEC: float = 1.7
const CHANGE_PER_SEC: float = 3.0
## Upper arm and forearm, near and far: 0 hangs down, 90 points ahead.
const HAND_ARM := Vector2(12.0, 74.0)
const HUG_ARMS: Array[Vector2] = [Vector2(-6.0, 88.0), Vector2(24.0, 104.0)]
## Clips in which nobody can hold on to a thing with their arms.
const LET_GO: Array[StringName] = [&"clip.fall", &"clip.faint", &"clip.knocked_back", &"clip.collapse"]

var id: StringName
var row: PropCatalog.Row
var hold_id: StringName
var look: PropLook
## The hand that has it, SideRig.NEAR or FAR.
var side: int = SideRig.NEAR
var _has_weapon: bool = false
## 1 once it is held as the free hands allow, less while it changes hands.
var _changed: float = 1.0
## On its way to the hands that already reach for it: shown by whoever moves
## it, not by the figure.
var is_coming: bool = false

## 1 to do with it what it is for: give it, play it, light the way.
var use_goal: float = 0.0
var _use: float = 0.0
## Degrees a hanging thing is out of plumb, and how fast that changes.
var _swing: float = 0.0
var _swing_speed: float = 0.0
var _hand_x: float = INF
var _hand_speed: float = 0.0
var _beat: float = 0.0
# How far each arm has gone from what the pose does to what the prop needs.
var _weights := PackedFloat32Array([0.0, 0.0])


func _init(prop_id: StringName, asked_hold: StringName = &"", color := ScreenplayActor.NO_COLOR) -> void:
	id = prop_id
	row = PropCatalog.get_row(prop_id)
	hold_id = asked_hold if asked_hold != &"" else (row.hold_id if row.hold_id != &"" else PropCatalog.HAND)
	look = PropLook.new(color)
	look.is_held = true


func is_on_back() -> bool:
	return hold_id == PropCatalog.BACK


## Whether the figure hides it: turned its back, or has it at its far side.
func is_behind(s: SideSubject) -> bool:
	if is_on_back():
		return not s.is_back
	return s.is_back or (s.frame.held != null and s.frame.held.is_behind(s))


## Bends the arms of `shown` round it. `is_gesturing`: a clip is telling
## something with them.
func lay(shown: SidePose, clip_id: StringName, is_gesturing: bool, delta: float) -> void:
	var v := shown.v
	var has_weapon := v[SidePose.SHEATHED] <= 0.0 or (v[SidePose.HOLD] > 0.0 and v[SidePose.LOOSE] <= 0.0)
	side = SideRig.FAR if has_weapon else SideRig.NEAR
	if has_weapon != _has_weapon and _weights[0] + _weights[1] > 0.0:
		_changed = 0.0
	_changed = move_toward(_changed, 1.0, delta * CHANGE_PER_SEC)
	_has_weapon = has_weapon
	_use = move_toward(_use, use_goal, delta * USE_PER_SEC)
	_beat = _beat + delta if _use >= 1.0 else 0.0
	for arm: int in 2:
		var is_needed := not is_on_back() and (arm == side or ((hold_id == PropCatalog.HUG or _is_solved()) and not has_weapon))
		if LET_GO.has(clip_id):
			is_needed = false
		elif is_gesturing:
			# In the arms it stays with the far one while the near one gestures.
			is_needed = is_needed and hold_id == PropCatalog.HUG and arm == SideRig.FAR and v[SidePose.TWO] < 0.5
		_weights[arm] = move_toward(_weights[arm], float(is_needed), delta * FREE_PER_SEC)
		if _is_solved():
			if _weights[arm] > 0.5:
				v[SidePose.KF] = 1.0 if arm == SideRig.NEAR else v[SidePose.KF]
			if has_weapon and arm == SideRig.FAR:
				v[SidePose.TWO] = lerpf(v[SidePose.TWO], 0.0, smoothstep(0.0, 1.0, _weights[arm]))
			continue
		var weight := smoothstep(0.0, 1.0, _weights[arm])
		if weight <= 0.0:
			continue
		var goal := HUG_ARMS[arm] if hold_id == PropCatalog.HUG else HAND_ARM
		var lean := SideRig.wrap(v[SidePose.SP]) * 0.5
		v[SidePose.U + arm] = lerpf(SideRig.wrap(v[SidePose.U + arm]), goal.x + lean, weight)
		v[SidePose.L + arm] = lerpf(SideRig.wrap(v[SidePose.L + arm]), goal.y + lean, weight)
		for field: int in [SidePose.W, SidePose.O, SidePose.Q, SidePose.IN]:
			v[field + arm] = lerpf(v[field + arm], 0.0, weight)
		v[SidePose.OPEN + arm] = lerpf(v[SidePose.OPEN + arm], 0.25, weight)
		if arm == SideRig.NEAR:
			v[SidePose.KF] = lerpf(v[SidePose.KF], 1.0, weight)
		elif has_weapon:
			v[SidePose.TWO] = lerpf(v[SidePose.TWO], 0.0, weight)


# Drawn with real hands in space; on the back there are none.
func _is_solved() -> bool:
	return not is_on_back() and SideHold.has(id)


## As if it had been held or used so for long.
func settle() -> void:
	_use = use_goal
	_changed = 1.0


func get_weight(arm: int) -> float:
	return smoothstep(0.0, 1.0, _weights[arm])


## How it is held in a figure with these joints, or null.
func solve(frame: SideFrame) -> SideHeld:
	if not _is_solved():
		return null
	var is_hanging := SideHold.get_hold(id, SideHold.CARRIED).is_hanging
	var swing_deg := _swing if is_hanging else 0.0
	var use := smoothstep(0.0, 1.0, _use)
	var held := SideHeld.new(id, use, frame, swing_deg, _beat, _has_weapon)
	if _changed < 1.0:
		held.come_from(SideHeld.new(id, use, frame, swing_deg, _beat, not _has_weapon), smoothstep(0.0, 1.0, _changed))
	return held


## What hangs from a hand lags behind it and swings out.
func swing(frame: SideFrame, travel: float, delta: float) -> void:
	const PLUMB: float = 52.0
	const DRAG: float = 3.0
	const PUSH: float = 1.1
	const FARTHEST: float = 24.0
	if frame == null or not _is_solved():
		return
	var x := frame.local[SideRig.HA + side].x + frame.pose.v[SidePose.X] + travel
	var speed := 0.0 if _hand_x == INF else clampf((x - _hand_x) / delta, -120.0, 120.0)
	var push := 0.0 if _hand_x == INF else (speed - _hand_speed) / delta
	_hand_x = x
	_hand_speed = speed
	_swing_speed += (-PLUMB * _swing - DRAG * _swing_speed - PUSH * clampf(push, -400.0, 400.0)) * delta
	_swing = clampf(_swing + _swing_speed * delta, -FARTHEST, FARTHEST)


## Where it is on the figure: from the prop's own space to the one the figure
## is drawn in.
func get_place(frame: SideFrame, project: Callable) -> Transform2D:
	const UP_THE_CHEST: float = 0.36
	const BEFORE_CHEST: float = 9.0
	const BEFORE_BELLY: float = 15.0
	const BEHIND_BACK: float = 13.0
	const BACK_TURN: float = 14.0
	if frame.held != null:
		return frame.held.get_place(project)
	var trunk := frame.trunk
	var ahead := SideRig.dir(90.0 - trunk.lean, 1.0)
	var middle := trunk.waist.lerp(trunk.nape, UP_THE_CHEST)
	var at: Vector2
	var turn := row.turn
	match hold_id:
		PropCatalog.HUG:
			at = project.call(middle + ahead * (BEFORE_BELLY if frame.body.has_belly else BEFORE_CHEST), 0.0)
			turn += trunk.lean * 0.6
		PropCatalog.BACK:
			at = project.call(middle - ahead * BEHIND_BACK, 0.0)
			turn = BACK_TURN + trunk.lean
		_:
			at = frame.at[SideRig.HA + side] if project == frame.project else project.call(frame.local[SideRig.HA + side], frame.aside[SideRig.HA + side])
	return Transform2D(deg_to_rad(turn) + frame.rotation, at).translated_local(-row.grip)


## Before the figure when it is on the back, between body and near arm
## otherwise. What is in a hand is put away while it has a book or a bowl.
func paint(brush: SideBrush, s: SideSubject) -> void:
	if _is_shown(s):
		_paint(brush, s, false)
		# The drawing from above has no turn for what is over the hands.
		if _is_from_above(s) and row.pack != null:
			_paint(brush, s, true)


## What of it lies over the hands that hold it, after them.
func paint_over(brush: SideBrush, s: SideSubject) -> void:
	if row.pack != null and _is_shown(s) and not _is_from_above(s):
		_paint(brush, s, true)


func _paint(brush: SideBrush, s: SideSubject, is_over: bool) -> void:
	var before := brush.canvas.transform
	look.is_over = is_over
	look.aim = rad_to_deg(atan2(s.frame.sine, s.frame.cosine))
	look.seen = PropPack.ABOVE if _is_from_above(s) else PropPack.SIDE
	look.is_mirrored = s.face.is_mirrored
	if s.frame.held != null:
		s.frame.held.show(look, s)
	var place := get_place(s.frame, s.project)
	if s.frame.held != null:
		look.line = 1.0 / maxf(place.x.length(), 0.1)
	brush.canvas.transform = before * place
	row.paint.call(brush, look)
	brush.canvas.transform = before


## The light it gives, over the whole figure.
func paint_glow(brush: SideBrush, s: SideSubject) -> void:
	if row.has_glow() and _is_shown(s):
		PropGlow.paint(brush.canvas, get_place(s.frame, s.project) * row.glow_at, row, look.seconds)


static func _is_from_above(s: SideSubject) -> bool:
	return s.project != s.frame.project


func _is_shown(s: SideSubject) -> bool:
	return not is_coming and not (hold_id == PropCatalog.HAND and SideProps.is_held(s))
