class_name SideElderFlaps
extends RefCounted
## The lower part of a coat: one cloth between its front and back flap,
## gathered in the sash. Hers is a long skirt round both legs, his shows
## the trousers.

## Her skirt: how long it is beside its strands, and on the body.
const _HER_SHARE: Dictionary[SideLook.Outfit, float] = {SideLook.Outfit.ELDER_COAT: 1.8, SideLook.Outfit.ELDER_LONG_COAT: 1.56}
const _HER_LENGTH: Dictionary[SideLook.Outfit, float] = {SideLook.Outfit.ELDER_COAT: 28.0, SideLook.Outfit.ELDER_LONG_COAT: 30.0}
const _GROUND: float = -1.5

var outline: PackedVector2Array
## It covers the thighs of a seated figure by itself.
var is_closed: bool

var _brush: SideBrush
var _s: SideSubject
var _body: SideElderBody
var _dark: PackedVector2Array
var _light: PackedVector2Array
var _first := PackedVector2Array()
var _last := PackedVector2Array()
var _closed: SideSkirt


func _init(brush: SideBrush, subject: SideSubject, body: SideElderBody) -> void:
	_brush = brush
	_s = subject
	_body = body
	is_closed = not SideElderFace.is_man(subject)
	var open := absf(subject.frame.sine) if subject.frame.is_flat else absf(sin(deg_to_rad(subject.frame.turn_deg)))
	_spread(open)
	if is_closed:
		_close(open)
		return
	_last = SideSeated.hang_flap(_s, _last)
	_dark = ShapeCanvas.smooth(_first, 8)
	_light = ShapeCanvas.smooth(_last, 8)
	var back := _light.duplicate()
	back.reverse()
	outline = _dark + _get_hem(0.0) + back
	if _first[2].x >= _last[2].x:
		var swap := _dark
		_dark = _light
		_light = swap


## `lap`: cloth that lies on the thigh of a seated figure, or empty.
func paint(lap: PackedVector2Array) -> void:
	if _s.has_bare_chest:
		return
	if not lap.is_empty():
		_brush.add(lap, _s.colors[SidePalette.COAT])
	var shade := _dark.duplicate()
	for index: int in range(_dark.size() - 1, -1, -1):
		shade.append(_dark[index].lerp(_light[index], 0.2 + 0.08 * sin(index * 0.25)))
	_brush.add(outline, _s.colors[SidePalette.COAT])
	_brush.shade_area(shade, _s.colors[SidePalette.COAT_DARK])
	_brush.flush()
	if _s.is_plain:
		return
	_brush.canvas.push_clip(outline)
	for fold: Vector2 in [Vector2(0.3, SidePalette.COAT_LIGHT), Vector2(0.54, SidePalette.COAT_DARK), Vector2(0.76, SidePalette.COAT_DARK)]:
		var line := PackedVector2Array()
		for index: int in range(_dark.size() / 4, _dark.size(), 3):
			line.append(_light[index].lerp(_dark[index], fold.x))
		_brush.trim(line, _s.colors[int(fold.y)], 0.7)
	if _s.look.costume == null:
		_brush.trim(_get_hem(1.2), _s.colors[SidePalette.GOLD], 1.4)
	_brush.canvas.pop_clip(1)


func paint_costume(torso: PackedVector2Array, with_skirt: bool = true) -> void:
	if _s.look.costume != null and (_s.has_bare_chest or not with_skirt):
		SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, torso, 1.8))
	elif _s.look.costume != null:
		SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, torso, 1.8), SideClothChart.on_skirt(_s, outline, _dark, _light))


# Both edges, from the strands of the two flaps.
func _spread(open: float) -> void:
	var front := _s.strands[SideStrands.TAIL_F]
	var back := _s.strands[SideStrands.TAIL_B]
	var share: float = _HER_SHARE.get(_s.look.outfit, 1.0) if is_closed else 1.0
	if _s.look.costume != null:
		share *= _s.look.costume.get_coat_share()
	for index: int in front.size():
		var t := float(index) / (front.size() - 1)
		var middle := front[index].lerp(back[index], 0.5)
		var half := (front[index] - back[index]) / 2.0
		half.x += _s.frame.face * open * (_body.across[0] + 0.2 + 1.4 * t)
		half.y *= 1.0 - open * 0.8
		_first.append(middle + half)
		_last.append(middle - half)
	SideSkirt.tuck_in(_first, _last, _body.across[0] - 0.4, clampf((open - 0.7) / 0.3, 0.0, 1.0))
	_first = _stretch(_first, share)
	_last = _stretch(_last, share)


# The line made `share` times as long, straight on beyond its end.
static func _stretch(edge: PackedVector2Array, share: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in edge.size():
		var at := index * share
		var from := mini(edge.size() - 2, int(at))
		var point := edge[from].lerp(edge[from + 1], at - from)
		out.append(Vector2(point.x, minf(_GROUND, point.y)))
	return out


func _close(open: float) -> void:
	var front := _first[0]
	var back := _last[0]
	if _s.is_full:
		var half := _s.frame.face * _body.across[0] * open
		front.x = _s.at[SideRig.PELVIS].x + half
		back.x = _s.at[SideRig.PELVIS].x - half
	_closed = SideSkirt.new(front, back, _s.frame.face)
	_closed.ease_width = 0.9
	_closed.can_sit = not _s.is_full
	_closed.down = Vector2.ZERO if _s.is_full else Vector2.DOWN
	_closed.add_sway(_first.slice(1))
	_closed.add_sway(_last.slice(1))
	for side: int in 2:
		_closed.add_leg(PackedVector2Array([_s.joint(SideRig.HIP, side), _s.joint(SideRig.KN, side), _s.joint(SideRig.AN, side)]), Vector3(_body.thigh_width.x, _body.thigh_width.y, _body.shin_width.x))
	var length: float = _HER_LENGTH.get(_s.look.outfit, 28.0)
	if _s.look.costume != null:
		length *= _s.look.costume.get_coat_share()
	_closed.cut(minf(length, front.distance_to(_first[-1]) - 0.4) if _s.is_full else length)
	SideSeated.fill_out(_s, _closed)
	outline = _closed.outline
	_dark = _closed.dark
	_light = _closed.light


# The waving lower edge, `lift` above the real one.
func _get_hem(lift: float) -> PackedVector2Array:
	const STEPS: int = 10
	if is_closed:
		return _closed.get_hem(lift)
	var end := _first.size() - 1
	var points := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		var low := _first[end].lerp(_last[end], t)
		var along := (low - _first[end - 2].lerp(_last[end - 2], t)).normalized()
		points.append(low + along * (1.6 * sin(t * PI) + 0.4 * sin(t * 13.0) - lift))
	return points
