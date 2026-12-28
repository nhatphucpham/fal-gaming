class_name AbovePainter
extends RefCounted
## Paints one moment of a figure as it is seen from above: its own drawing,
## made from the same pose, look and strands as the side view's, so every
## clip and every outfit works in both. Parts are painted in the order of how
## near they are to the eye.
## [codeblock]
## var painter := AbovePainter.new(brush)
## painter.paint(motion.frame, motion.strands.points, look, face, AboveView.new(58.0))
## [/codeblock]


class Part:
	extends RefCounted
	var depth: float
	var paint: Callable

	func _init(how_near: float, painter: Callable) -> void:
		depth = how_near
		paint = painter


## A prop it carries, or null.
var carried: SideCarried
## Where the whole figure stands on its canvas.
var base := Transform2D()

var _brush: SideBrush
var _parts: Array[Part] = []


func _init(brush: SideBrush) -> void:
	_brush = brush


## `ghost_age` and `ahead` as SidePainter has them.
func paint(frame: SideFrame, strands: Array[PackedVector2Array], look: SideLook, face: SideFace, view: AboveView, ghost_age: int = -1, ahead: float = 0.0) -> void:
	var is_plain := ghost_age >= 0
	_brush.place = base * Transform2D(0.0, Vector2(ahead, 0.0))
	_brush.canvas.transform = _brush.place
	_brush.is_plain = is_plain
	var subject := SideSubject.new(frame, strands, look, face, look.get_faded(ghost_age) if is_plain else look.palette, is_plain)
	subject.project = func(point: Vector2, z: float = 0.0) -> Vector2: return view.project(frame.stand(point, z))
	if not is_plain:
		subject.carried = carried
	var above := AboveSubject.new(view, _brush, subject)
	if subject.has_shield:
		_turn_shield(above)
	if not is_plain:
		SideLight.paint_glow(_brush.canvas, subject)
	_paint_parts(above)
	if not is_plain:
		SideProps.paint_front(_brush, subject)
		SideLight.paint_front(_brush.canvas, subject)
		if carried != null:
			carried.paint_glow(_brush, subject)


func _turn_shield(above: AboveSubject) -> void:
	var solid := above.solid
	var frame := solid.frame
	var eye := above.view.out
	var before_turn := Vector3(eye.x * frame.cosine + eye.z * frame.sine, -eye.y, eye.z * frame.cosine - eye.x * frame.sine)
	var hand := solid.at[SideRig.HA_B]
	var aside := hand.z * frame.cosine - (hand.x - frame.at[SideRig.PELVIS].x) * frame.sine
	above.s.get_shield().turn_to(before_turn, aside - frame.aside[SideRig.HA_B])


func _paint_parts(above: AboveSubject) -> void:
	const TIE: float = 0.4
	const UNDER_ALL: float = -1000.0
	const OVER_SLEEVE: float = 4.0
	var s := above.s
	var dress := AboveDress.new(above)
	var gear := AboveGear.new(above)
	var head := AboveHead.new(above)
	var trunk := dress.get_trunk_depth()
	if gear.has_furniture():
		_add(-1000.0, gear.paint_seat)
		_add(gear.get_table_depth(), gear.paint_table)
	if s.v[SidePose.SKETCH] > 0.0:
		_add(-1001.0, func() -> void: _paint_sketch(above))
	for side: int in 2:
		if s.v[SidePose.ASTRIDE] <= 0.0 or side == SideRig.NEAR:
			_add(dress.get_legs_depth(side), dress.paint_leg.bind(side))
		_add(dress.get_arm_depth(side), dress.paint_arm.bind(side))
	_add(dress.get_skirt_depth(), dress.paint_skirt)
	_add(trunk + TIE, dress.paint_trunk)
	# Hair lies on the back: over it when that is turned to us.
	var is_back_up := above.solid.ahead.dot(above.view.out) < 0.0
	var over_trunk := maxf(head.get_depth(), trunk + 1.0) if above.solid.up.dot(above.view.out) > 0.0 else head.get_depth()
	_add(over_trunk, head.paint)
	if not s.look.accessories.is_empty():
		_add(trunk + TIE * 1.8 if is_back_up else UNDER_ALL, SideCape.paint_above.bind(above))
		_add(over_trunk - TIE, func() -> void: SideAccessoryPainter.paint_neck(_brush, s, above.get_neck_spots()))
	_add(trunk + (TIE * 2.0 if is_back_up else -TIE), head.paint_fall)
	if s.look.hairdo != null:
		_add(over_trunk - TIE / 2.0, head.paint_side_falls.bind(false))
		_add(over_trunk + TIE / 2.0, head.paint_side_falls.bind(true))
	var has_weapon := gear.has_weapon() and not s.frame.is_weapon_free
	if s.frame.is_weapon_free:
		_add((above.get_depth(SideRig.TIP) + above.get_depth(SideRig.BUTT)) / 2.0, func() -> void: SideSpearPainter.paint(_brush, s))
	if s.has_scabbard:
		_add(gear.get_scabbard_depth(), gear.paint_scabbard)
		if s.v[SidePose.SHEATHED] > 0.0:
			_add(maxf(above.get_depth(SideRig.HILT), gear.get_scabbard_depth() + TIE), gear.paint_sheathed_hilt)
	if s.has_shield:
		_add(gear.get_shield_depth(), gear.paint_shield)
	if SideRace.has_fur(s.look.race) or s.look.weapon == SideLook.Weapon.BOW:
		_add(trunk + (TIE * 1.5 if is_back_up else -TIE * 2.0), func() -> void: _paint_load(s))
	_add_hands(above, dress, gear, has_weapon, OVER_SLEEVE)
	if s.carried != null:
		var is_behind := s.carried.is_on_back() != is_back_up
		_add(trunk - TIE * 3.0 if is_behind else maxf(trunk + 1.0, above.get_depth(SideRig.HA, s.carried.side) + OVER_SLEEVE - 0.1), s.carried.paint.bind(_brush, s))
	# Here, since a Callable does not keep the painter it belongs to alive.
	_parts.sort_custom(func(a: Part, b: Part) -> bool: return a.depth < b.depth)
	for part: Part in _parts:
		part.paint.call()
	_parts.clear()


func _add_hands(above: AboveSubject, dress: AboveDress, gear: AboveGear, has_weapon: bool, over: float) -> void:
	var s := above.s
	var near := above.get_depth(SideRig.HA, SideRig.NEAR) + over
	var far := above.get_depth(SideRig.HA, SideRig.FAR) + over
	if s.v[SidePose.BOW] > 0.0:
		_add(far - 0.2, SideGearPainter.paint_bow.bind(_brush, s))
		_add(maxf(near, far) + 0.1, SideGearPainter.paint_string.bind(_brush, s))
	# At the scabbard the hand is beyond the forearm, which must not hide it.
	var on_hilt := maxf(near, dress.get_arm_depth(SideRig.NEAR) + 0.2)
	if has_weapon and s.frame.across > 0.0 and s.frame.is_blade_sliding:
		_add(near, gear.paint_blade)
		_add(on_hilt, gear.paint_held_hilt)
		_add(far, dress.paint_hand.bind(SideRig.FAR))
		return
	if has_weapon and s.v[SidePose.LOOSE] <= 0.0:
		_add(near, gear.paint_weapon.bind(dress))
		if SideGrip.holds(s, SideRig.FAR) or s.v[SidePose.HOLD] > 0.0 and s.v[SidePose.TWO] > 0.5:
			return
		_add(far, dress.paint_hand.bind(SideRig.FAR))
		return
	if s.v[SidePose.LOOSE] > 0.0:
		_add((above.get_depth(SideRig.TIP) + above.get_depth(SideRig.BUTT)) / 2.0, func() -> void: SideSpearPainter.paint(_brush, s))
	if SideGrip.rests(s):
		_add(on_hilt, SideGrip.paint_fist.bind(_brush, s, SideRig.NEAR))
		_add(far, dress.paint_hand.bind(SideRig.FAR))
		return
	for side: int in 2:
		_add(near if side == SideRig.NEAR else far, dress.paint_hand.bind(side))
	if not s.is_plain and s.v[SidePose.PROP] > 0.0 and not (s.is_full and s.is_front):
		_add(near - 0.1, SideProps.paint_held.bind(_brush, s))


func _paint_load(s: SideSubject) -> void:
	SideLoadPainter.paint(_brush, s, SideLoadPainter.Place.AHEAD if s.is_back else SideLoadPainter.Place.BEHIND)


# Drawn as it is seen from the side, where the ground is flatter.
func _paint_sketch(above: AboveSubject) -> void:
	const FROM_SIDE: float = 0.62
	var before := _brush.canvas.transform
	_brush.canvas.transform = before * Transform2D(0.0, Vector2(1.0, sin(deg_to_rad(above.view.pitch)) / FROM_SIDE), 0.0, Vector2.ZERO)
	SideToys.paint_sketch(_brush, above.s)
	_brush.canvas.transform = before


func _add(depth: float, painter: Callable) -> void:
	_parts.append(Part.new(depth, painter))
