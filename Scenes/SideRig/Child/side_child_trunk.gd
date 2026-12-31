class_name SideChildTrunk
extends RefCounted
## The middle of a child: the coat's skirt, chest and round belly, collar,
## sash and the bow at its back.

## How long the cloth is beside its strands, by outfit.
const _HEMS: Dictionary[SideLook.Outfit, float] = {SideLook.Outfit.CHILD_COAT: 1.8, SideLook.Outfit.CHILD_SHIRT: 0.55}
const _SHADE := Color(0.227, 0.078, 0.22)

var skirt: PackedVector2Array
var torso: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _front: PackedVector2Array ## Edges of the skirt.
var _behind: PackedVector2Array
var _closed: SideSkirt ## The long coat goes round both legs; a shirt does not.
var _wide: float
var _neck: SideNeck
var _spine_deg: float
var _lean_deg: float
## The edge of the shade down the body.
var _shade_line := PackedVector2Array()


func _init(brush: SideBrush, subject: SideSubject) -> void:
	_brush = brush
	_s = subject
	_wide = absf(_s.frame.sine) if _s.frame.is_flat else absf(sin(deg_to_rad(_s.v[SidePose.YAW])))
	_spine_deg = _s.v[SidePose.SP]
	_lean_deg = _s.frame.trunk.lean
	_cut_skirt()
	_cut_torso()


func paint_skirt() -> void:
	var last := _front.size() - 1
	var dark := _front if _front[last / 3].x < _behind[last / 3].x else _behind
	var light := _behind if dark == _front else _front
	var inner := PackedVector2Array()
	for index: int in range(last, -1, -1):
		inner.append(dark[index].lerp(light[index], 0.2 + 0.08 * sin(index * 0.25)))
	_brush.add(skirt, _s.colors[SidePalette.COAT])
	_brush.shade_area(dark + inner, _s.colors[SidePalette.COAT_DARK])
	_brush.flush(SideChildDress.LINE)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(skirt)
	for fold: Vector2 in [Vector2(0.3, SidePalette.COAT_LIGHT), Vector2(0.56, SidePalette.COAT_DARK), Vector2(0.78, SidePalette.COAT_DARK)]:
		var line := PackedVector2Array()
		for index: int in range(4, mini(last, 20) + 1, 4):
			line.append(light[index].lerp(dark[index], fold.x))
		_brush.trim(line, _s.colors[int(fold.y)], 0.6)
	if _s.look.costume == null:
		_brush.trim(_get_hem(1.1), _s.colors[SidePalette.GOLD], 1.3)
	_brush.canvas.pop_clip(1)


## Seen from the side: neck and body.
func paint_torso() -> void:
	_brush.add(_neck.outline, _s.colors[SidePalette.SKIN])
	_brush.shade_area(_neck.shade, _s.colors[SidePalette.SKIN_DARK])
	_brush.add(torso, _s.colors[SidePalette.COAT])
	_brush.shade_area(_get_shade(), _s.colors[SidePalette.COAT_DARK])
	_brush.flush(SideChildDress.LINE)


## Seen from front or back: upper arms and body in one.
func paint_torso_with(arms: Array[SideChildArm]) -> void:
	for arm: SideChildArm in arms:
		arm.ink_upper()
	_brush.ink(torso, SideChildDress.LINE)
	_brush.ink(_neck.outline, SideChildDress.LINE)
	for arm: SideChildArm in arms:
		arm.fill_upper(torso)
	_brush.fill(_neck.outline, _s.colors[SidePalette.SKIN])
	if not _s.is_plain:
		_neck.cast_shade(_brush, _s)
	_brush.fill(torso, _s.colors[SidePalette.COAT])
	if _s.is_plain:
		return
	_brush.canvas.push_clip(torso)
	_brush.fill(_get_shade(), _s.colors[SidePalette.COAT_DARK])
	_brush.canvas.pop_clip(1)


func paint_collar() -> void:
	if _s.is_plain:
		return
	if not _s.is_back and _s.look.costume == null:
		var from := _rim(SideRig.NECK, -2.4, -1.4, 2.6)
		var to := _at(SideRig.WAIST, 3.2 * _s.frame.face if _s.is_front else 5.4, 1.0)
		_brush.canvas.push_clip(torso)
		if _s.is_front:
			_brush.trim(SideBrush.curve(PackedVector2Array([_rim(SideRig.NECK, 2.4, -1.4, 2.6), _at(SideRig.NECK, 0.0, 1.8), _at(SideRig.NECK, 1.0, 3.4)])), _s.colors[SidePalette.GOLD], 1.5)
		_brush.trim(SideBrush.curve(PackedVector2Array([from, _at(SideRig.NECK, 1.4 if _s.is_front else 3.8, 4.6), to])), _s.colors[SidePalette.GOLD], 1.5)
		_brush.canvas.pop_clip(1)
	# The chin's shadow on the collar.
	var chin := SideBrush.ellipse(_s.at[SideRig.NECK] + Vector2(-0.8, -0.6), Vector2(6.0, 2.2 if _s.is_back else 3.0))
	_brush.canvas.push_clip(torso)
	_brush.fill(chin, Color(_SHADE, 0.2))
	_brush.canvas.pop_clip(1)


func paint_costume(with_skirt: bool = true) -> void:
	if _s.look.costume != null:
		SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, torso, 1.8), SideClothChart.on_skirt(_s, skirt, _front, _behind) if with_skirt else null)


func paint_sash() -> void:
	if _s.look.costume != null and not _s.has_sash:
		return
	var pelvis := _s.at[SideRig.PELVIS]
	var waist := _s.at[SideRig.WAIST]
	var sash := SideBrush.blob(PackedVector2Array([
		_rim(SideRig.PELVIS, -4.9, 0.0, 5.1), _rim(SideRig.PELVIS, -4.6, -4.9, 4.9), _at(SideRig.PELVIS, 0.0, -4.6),
		_rim(SideRig.PELVIS, 5.4, -4.9, 4.9), _rim(SideRig.PELVIS, 5.5, 0.0, 5.1), _at(SideRig.PELVIS, 0.0, 0.7)]))
	_brush.add(sash, _s.colors[SidePalette.SASH])
	_brush.shade_area(PackedVector2Array([Vector2(_shade_line[1].x + 0.6, waist.y - 4.0), Vector2(_shade_line[0].x + 0.4, pelvis.y + 4.0), pelvis + Vector2(-14.0, 4.0), Vector2(pelvis.x - 14.0, waist.y - 4.0)]), _s.colors[SidePalette.SASH_DARK])
	_brush.flush(SideChildDress.LINE)
	if _s.is_front:
		return
	var knot := _at(SideRig.PELVIS, 0.0 if _s.is_back else -5.0, -2.8)
	var loops: Array[Vector2] = [Vector2(-3.6, -2.4), Vector2(3.6, -2.4) if _s.is_back else Vector2(-4.2, 1.6)]
	for loop: Vector2 in loops:
		_brush.add(SideBrush.limb(knot, knot + loop * Vector2(1.0 if _s.is_back else _s.frame.face, 1.0), 0.9, 1.7), _s.colors[SidePalette.SASH])
	_brush.add(SideBrush.dot(knot, 1.4), _s.colors[SidePalette.SASH_DARK])
	_brush.flush(SideChildDress.LINE)


# One cloth between the strands in front and behind, narrow in the sash; a
# spin spreads it.
func _cut_skirt() -> void:
	var ahead := _s.strands[SideStrands.TAIL_F]
	var back := _s.strands[SideStrands.TAIL_B]
	var last := ahead.size() - 1
	var flare := _s.v[SidePose.FLARE]
	var fronts := PackedVector2Array()
	var backs := PackedVector2Array()
	for index: int in last + 1:
		var t := float(index) / last
		var middle := (ahead[index] + back[index]) / 2.0 - Vector2(0.0, flare * t * 3.4)
		var half := (ahead[index] - back[index]) / 2.0
		half.x += _s.frame.face * (_wide * (4.6 + 4.0 * t) + 0.7 * t + flare * t * 5.0)
		half.y *= 1.0 - _wide * 0.8
		fronts.append(middle + half)
		backs.append(middle - half)
	var hem: float = _HEMS.get(_s.look.outfit, 1.0)
	if _s.look.costume != null and _s.look.outfit == SideLook.Outfit.CHILD_COAT:
		hem *= _s.look.costume.get_coat_share()
	fronts = _shorten(fronts, hem)
	backs = _shorten(backs, hem)
	if _s.look.outfit == SideLook.Outfit.CHILD_COAT:
		_close_skirt(fronts, backs)
		return
	backs = SideSeated.hang_flap(_s, backs)
	_front = ShapeCanvas.smooth(fronts, 8)
	_behind = ShapeCanvas.smooth(backs, 8)
	var edge := _behind.duplicate()
	edge.reverse()
	skirt = _front + _get_hem(0.0) + edge


func _close_skirt(fronts: PackedVector2Array, backs: PackedVector2Array) -> void:
	const LENGTH: float = 18.5
	const WAIST: float = 4.8
	const BLOWN: float = 0.05
	const BEHIND: float = 9.0
	var is_blown := _s.v[SidePose.FLARE] > BLOWN
	var out := Vector2(WAIST * _wide * _s.frame.face, 0.0)
	var pelvis := Vector2(_s.at[SideRig.PELVIS].x, 0.0)
	var front := pelvis + out + Vector2(0.0, fronts[0].y) if _s.is_full else fronts[0]
	var back := pelvis - out + Vector2(0.0, backs[0].y) if _s.is_full else backs[0]
	_closed = SideSkirt.new(front, back, _s.frame.face)
	_closed.ease_width = 0.9
	_closed.can_sit = not _s.is_full and not is_blown
	_closed.down = Vector2.ZERO if _s.is_full else Vector2.DOWN
	var crouch := SideSeated.get_crouch(_s)
	if crouch > 0.0:
		# No train: it lies on the calves.
		for index: int in backs.size():
			backs[index].x = lerpf(backs[index].x, _s.frame.face * maxf(backs[index].x * _s.frame.face, pelvis.x * _s.frame.face - BEHIND), crouch)
	_closed.add_sway(fronts.slice(1))
	_closed.add_sway(backs.slice(1))
	for side: int in 2:
		_closed.add_leg(PackedVector2Array([_s.joint(SideRig.HIP, side), _s.joint(SideRig.KN, side), _s.joint(SideRig.AN, side)]), SideChildLeg.WIDTHS)
	var length := LENGTH * (_s.look.costume.get_coat_share() if _s.look.costume != null else 1.0)
	_closed.cut(minf(length, front.distance_to(fronts[-1]) - 0.4) if _s.is_full and not is_blown else length)
	SideSeated.fill_out(_s, _closed)
	_front = _closed.first
	_behind = _closed.last
	skirt = _closed.outline


static func _shorten(edge: PackedVector2Array, share: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in edge.size():
		var at := index * share
		var from := mini(edge.size() - 2, int(at))
		out.append(edge[from].lerp(edge[from + 1], at - from))
	return out


# Rounded and a little wavy; `lift` moves it up the cloth.
func _get_hem(lift: float) -> PackedVector2Array:
	const POINTS: int = 10
	const ABOVE: int = 17
	if _closed != null:
		return _closed.get_hem(lift)
	var out := PackedVector2Array()
	for index: int in POINTS + 1:
		var t := float(index) / POINTS
		var at := _front[-1].lerp(_behind[-1], t)
		var way := (at - _front[-ABOVE].lerp(_behind[-ABOVE], t)).normalized()
		out.append(at + way * (1.5 * sin(PI * t) - lift))
	return out


# Small chest, round belly, sloping shoulders.
func _cut_torso() -> void:
	torso = SideBrush.blob(PackedVector2Array([
		_rim(SideRig.PELVIS, -4.4, 0.0, 5.0), _rim(SideRig.WAIST, -4.4, 0.0, 5.0), _rim(SideRig.NECK, -4.3, 6.0, 4.8), _rim(SideRig.NECK, -3.5, 2.6, 4.2), _rim(SideRig.NECK, -1.8, -0.4, 2.4),
		_rim(SideRig.NECK, 2.0, -0.2, 2.4), _rim(SideRig.NECK, 3.7, 2.8, 4.2), _rim(SideRig.NECK, 4.7, 6.2, 4.8), _rim(SideRig.WAIST, 5.6, 0.4, 5.0), _rim(SideRig.PELVIS, 4.9, 0.0, 5.0)]))
	_neck = SideHeads.make_neck(_brush, _s)
	for step: Vector3 in [Vector3(SideRig.PELVIS, 1.0, 2.6), Vector3(SideRig.WAIST, 0.0, 2.9), Vector3(SideRig.NECK, 5.0, 2.9), Vector3(SideRig.NECK, 2.0, 4.6)]:
		_shade_line.append(_at(int(step.x), 0.0, step.y) - Vector2(step.z, 0.0))


func _get_shade() -> PackedVector2Array:
	var out := ShapeCanvas.smooth(_shade_line, 8)
	out.append(_s.at[SideRig.NECK] - Vector2(14.0, 0.0))
	out.append(_s.at[SideRig.PELVIS] + Vector2(-14.0, 3.0))
	return out


# A point of the body beside `joint`, leaning with it.
func _at(joint: int, x: float, y: float) -> Vector2:
	return _s.frame.project(_s.frame.local[joint] + Vector2(x, y).rotated(deg_to_rad(_lean_deg if joint == SideRig.NECK else _spine_deg)))


# The body's edge: `x` out seen from the side, `half` out from the front.
func _rim(joint: int, x: float, y: float, half: float) -> Vector2:
	var middle := _at(joint, 0.0, y)
	var out := _at(joint, x, y) - middle
	return middle + Vector2(out.x + signf(x) * _s.frame.face * _wide * half * (1.0 - absf(_s.frame.cosine) * 0.5), out.y * (1.0 - _wide * 0.8))
