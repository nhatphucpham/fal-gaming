class_name SideStoutCoat
extends RefCounted
## What covers a stout man's trunk: a crossed coat with its hem and sash,
## and by outfit an apron, embroidery with a jade pendant, or a monk's robe
## over one shoulder. All of it lies on the round SideStoutShape.

const _JADE := Color("7cc7a1")
const _CORD := Color("d8452f")
const _SASH_FROM: float = 1.99
const _SASH_TO: float = 2.24
## With a long skirt the coat itself ends in the sash.
const _LONG_COAT_END: float = 2.3
const _LAP: float = 2.9 ## Where the hem's border runs.

var shape: SideStoutShape
var outline: PackedVector2Array
var neck: Array[PackedVector2Array]

var _brush: SideBrush
var _s: SideSubject
var _tones: SideStoutTones
var _shade: PackedVector2Array
var _under: PackedVector2Array
var _skirt: SideSkirt


func _init(brush: SideBrush, subject: SideSubject, tones: SideStoutTones) -> void:
	_brush = brush
	_s = subject
	_tones = tones
	shape = SideStoutShape.new(subject.frame)
	outline = shape.get_outline(_LONG_COAT_END if _is_long() or subject.has_bare_chest else SideStoutShape.HEM)
	var top := shape.get_top()
	neck = [SideHeads.make_neck(brush, subject).outline, SideBrush.limb(top, _s.at[SideRig.NECK], 5.6, 5.2)]
	_shade = _get_shade()
	_under = _get_under()


## Fills the trunk; its ink is the dress's to draw, together with the arms.
func fill() -> void:
	for part: PackedVector2Array in neck:
		_brush.fill(part, _s.colors[SidePalette.SKIN])
	_brush.fill(outline, _tones.coat)
	if _s.is_plain:
		_paint_over()
		_paint_sash()
		return
	_brush.canvas.push_clip(outline)
	_brush.fill(_shade, _tones.coat_dark)
	_brush.fill(_under, _tones.coat_dark)
	if not _s.is_back and _s.look.outfit != SideLook.Outfit.APRON and not _s.has_bare_chest:
		_brush.fill(SideBrush.blob(shape.across_all([Vector2(0.86, 0.74), Vector2(0.98, 0.84), Vector2(1.24, 0.89), Vector2(1.36, 0.84), Vector2(1.16, 0.78)])), _tones.coat_light)
	_paint_collar()
	_paint_folds()
	_paint_over()
	_brush.canvas.pop_clip(1)
	_paint_costume()
	_paint_sash()
	if _s.look.has_beads and not _s.is_back:
		_paint_beads()
	_paint_chin_shade()


# The side away from the light, and the hollow over the sash.
func _get_shade() -> PackedVector2Array:
	const OUTSIDE: float = 9.0
	var marks: Array[Vector2] = [
		Vector2(0.05, 0.0), Vector2(0.3, 0.02 if _s.is_side else 0.13), Vector2(0.7, 0.13), Vector2(1.1, 0.15), Vector2(1.45, 0.2),
		Vector2(1.75, 0.32), Vector2(1.95, 0.5), Vector2(2.2, 0.24), Vector2(2.6, 0.2), Vector2(3.0, 0.24),
	]
	var points := ShapeCanvas.smooth(shape.across_all(marks), 6)
	for t: float in [3.0, 2.0, 1.0, 0.0]:
		points.append(shape.across(t, 0.0) - shape.right * OUTSIDE)
	points[-4] -= shape.right.orthogonal() * 6.0
	return points


# Right under the belly.
func _get_under() -> PackedVector2Array:
	return shape.around(1.98, 1.0) + ShapeCanvas.smooth(shape.across_all([Vector2(1.86, 0.0), Vector2(1.72, 0.2), Vector2(1.8, 0.5), Vector2(1.86, 0.8), Vector2(1.8, 1.02)]), 6)


## Marks (t, degrees) made by func(share: float) -> Vector2, share 0..1.
func _trace(steps: int, mark: Callable, color: Color, width: float) -> void:
	for run: PackedVector2Array in _get_traces(steps, mark):
		_brush.trim(run, color, width)


func _get_traces(steps: int, mark: Callable) -> Array[PackedVector2Array]:
	var marks := PackedVector2Array()
	for index: int in steps + 1:
		marks.append(mark.call(float(index) / steps))
	return shape.trace(marks)


# Bare skin between two crossed laps with their borders.
func _paint_collar() -> void:
	if _s.is_back or _s.look.costume != null:
		return
	if _s.is_front or shape.is_seen(0.3, 4.0):
		var points := PackedVector2Array()
		for mark: Vector2 in [Vector2(0.0, -46.0), Vector2(0.16, -24.0), Vector2(0.3, 4.0), Vector2(0.16, 30.0), Vector2(0.0, 50.0)]:
			points.append(shape.at(mark.x, mark.y))
		var up := shape.right.orthogonal() * 9.0
		points.append(points[4] + up)
		points.append(points[0] + up)
		_brush.fill(points, _s.colors[SidePalette.SKIN])
	_trace(8, func(k: float) -> Vector2: return Vector2(0.3 * pow(k, 1.2), -46.0 + 50.0 * k), _tones.trim, 2.3)
	_trace(16, func(k: float) -> Vector2: return Vector2(0.02 + 1.9 * pow(k, 1.25), 50.0 - 86.0 * pow(k, 0.62)), _tones.trim, 2.3)


func _paint_folds() -> void:
	for angle: float in [-118.0, -84.0, 84.0, 118.0, 150.0, 206.0]:
		_trace(3, func(k: float) -> Vector2: return Vector2(2.3 + 0.64 * k, angle), _tones.coat_dark, 0.9)
	if not _tones.is_robed and _s.look.costume == null:
		_trace(26, func(k: float) -> Vector2: return Vector2(_LAP, -180.0 + 360.0 * k), _tones.trim, 1.7)
	if not _s.is_back:
		return
	_trace(8, func(k: float) -> Vector2: return Vector2(0.3 + 1.4 * k, 180.0), _tones.coat_dark, 1.1)
	for way: float in [-1.0, 1.0]:
		_trace(6, func(k: float) -> Vector2: return Vector2(1.5 + 0.28 * k, 180.0 + way * (30.0 + 26.0 * k)), _tones.coat_dark, 1.0)


func _paint_over() -> void:
	match _s.look.outfit:
		SideLook.Outfit.APRON:
			_paint_apron()
		SideLook.Outfit.SILK:
			_paint_embroidery()
		SideLook.Outfit.KASAYA:
			_paint_robe()


# Cloth over the coat, in the coat's own light.
func _lay(cloth: Array[PackedVector2Array], ink: float) -> void:
	for part: PackedVector2Array in cloth:
		if ink > 0.0:
			_brush.ink(part, ink)
		_brush.fill(part, _tones.over)
		if _s.is_plain:
			continue
		_brush.canvas.push_clip(part)
		_brush.fill(_shade, _tones.over_dark)
		_brush.fill(_under, _tones.over_dark)
		_brush.canvas.pop_clip(1)


func _paint_apron() -> void:
	var half := func(t: float) -> float: return 27.0 + 37.0 * pow(clampf((t - 0.42) / 0.9, 0.0, 1.0), 0.7)
	for way: float in [-1.0, 1.0]:
		var strap := func(k: float) -> Vector2: return Vector2(0.44 - 0.42 * k, way * (26.0 + 22.0 * k))
		for run: PackedVector2Array in _get_traces(6, strap):
			_brush.line_around(run, 1.7, 1.3)
		_trace(6, strap, _tones.over, 1.7)
	_lay(shape.wrap(0.42, 2.82, func(t: float) -> float: return -half.call(t), half), 2.0)
	_trace(10, func(k: float) -> Vector2: return Vector2(2.7, -60.0 + 120.0 * k), _s.colors[SidePalette.SASH], 1.2)
	for angle: float in [-30.0, 6.0, 38.0]:
		_trace(3, func(k: float) -> Vector2: return Vector2(2.3 + 0.32 * k, angle), _tones.over_dark, 0.9)
	_trace(6, func(k: float) -> Vector2: return Vector2(0.5, -24.0 + 48.0 * k), _tones.over_dark, 1.0)


# A round pattern on the back.
func _paint_embroidery() -> void:
	const CENTER: float = 0.86
	if not _s.is_back or _s.is_plain:
		return
	for ring: Vector3 in [Vector3(0.34, 25.0, 1.6), Vector3(0.2, 14.0, 1.0)]:
		_trace(20, func(k: float) -> Vector2: return Vector2(CENTER + ring.x * sin(k * TAU), 180.0 + ring.y * cos(k * TAU)), _tones.trim, ring.z)
	for spot: Vector2 in [Vector2.ZERO, Vector2(0.27, 0.0), Vector2(-0.27, 0.0), Vector2(0.0, 19.5), Vector2(0.0, -19.5)]:
		_brush.fill(SideBrush.dot(shape.at(CENTER + spot.x, 180.0 + spot.y), 1.6 if spot == Vector2.ZERO else 0.8), _tones.trim)


# From the near shoulder down to the far hip.
func _paint_robe() -> void:
	var edge := func(t: float) -> float: return 96.0 - 210.0 * pow(clampf((t - 0.04) / 1.66, 0.0, 1.0), 0.8)
	_lay(shape.wrap(0.04, 2.96, edge, func(_t: float) -> float: return 246.0), 0.0)
	_trace(18, func(k: float) -> Vector2: return Vector2(0.04 + 1.66 * k, 96.0 - 210.0 * pow(k, 0.8)), SideBrush.INK, 1.3)
	for fold: float in [0.22, 0.44]:
		_trace(14, func(k: float) -> Vector2: return Vector2(0.1 + (1.62 + fold) * k, 98.0 - (196.0 - fold * 120.0) * pow(k, 0.8)), _tones.over_dark, 1.0)


func _paint_costume() -> void:
	const SHIRT_END: float = 2.62
	const TO_SASH: float = 2.05
	var costume := _s.look.costume
	if costume == null:
		return
	if costume.cut == SideCostume.Cut.SHIRT:
		SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, outline, TO_SASH if costume.has_bare_chest else SHIRT_END))
		return
	var skirt: SideClothChart
	if _skirt != null:
		skirt = SideClothChart.on_skirt(_s, _skirt.outline, _skirt.first, _skirt.last)
	else:
		var edges := _get_edges()
		skirt = SideClothChart.on_skirt(_s, outline, edges[0], edges[1])
	SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, outline, TO_SASH), skirt)


## The skirt of a long costume: it hangs from under the belly round both
## legs. Painted before the coat.
func paint_skirt() -> void:
	const LEG := Vector3(8.0, 6.2, 5.0)
	const FLARE := Vector2(2.2, -1.6) ## Ahead, and below the buttocks.
	const LENGTHS: Array[float] = [35.0, 21.0]
	if not _is_long():
		return
	var edges := _get_edges()
	_skirt = SideSkirt.new(edges[0][0], edges[1][0], _s.frame.face)
	_skirt.can_sit = not _s.is_full
	_skirt.down = Vector2.ZERO if _s.is_full else Vector2.DOWN
	var length := LENGTHS[_s.look.costume.cut]
	for index: int in 2:
		var edge := edges[index]
		# Falls on from the coat's hem.
		var out := signf((edge[0] - edges[1 - index][0]).x)
		edge.append(edge[0] + Vector2(out * (FLARE.x if _s.is_full else FLARE[index]), length))
		_skirt.add_sway(edge.slice(1))
	for side: int in 2:
		_skirt.add_leg(PackedVector2Array([_s.joint(SideRig.HIP, side), _s.joint(SideRig.KN, side), _s.joint(SideRig.AN, side)]), LEG)
	_skirt.cut(length)
	_brush.draw(_skirt.outline, _tones.coat)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(_skirt.outline)
	_brush.fill(_skirt.get_shade(0.18, 0.06, 0.34), _tones.coat_dark)
	_brush.canvas.pop_clip(1)


func _is_long() -> bool:
	return _s.look.costume != null and _s.look.costume.cut <= SideCostume.Cut.KNEE


# Front and back edge of the coat below the sash.
func _get_edges() -> Array[PackedVector2Array]:
	var right := PackedVector2Array()
	var left := PackedVector2Array()
	for t: float in [2.1, 2.4, 2.7, SideStoutShape.HEM]:
		right.append(shape.across(t, 1.0))
		left.append(shape.across(t, 0.0))
	var edges: Array[PackedVector2Array] = [right, left]
	if _s.frame.face < 0.0:
		edges.reverse()
	return edges


func _paint_sash() -> void:
	if _s.look.costume != null and not _s.has_sash:
		return
	var low := shape.around(_SASH_TO, 1.4)
	low.reverse()
	var dark := _s.colors[SidePalette.SASH_DARK]
	var sash := shape.around(_SASH_FROM, 1.2) + low
	_brush.draw(sash, _s.colors[SidePalette.SASH])
	if _s.is_plain:
		return
	var shadow := shape.around(2.05, 1.3)
	shadow.reverse()
	_brush.canvas.push_clip(sash)
	_brush.fill(shape.around(1.9, 1.2) + shadow, dark)
	_brush.fill(shape.across_all([Vector2(1.9, -0.1), Vector2(1.9, 0.2), Vector2(2.3, 0.17), Vector2(2.4, -0.1)]), dark)
	_brush.canvas.pop_clip(1)
	if _s.is_back and shape.is_seen(2.13, 180.0):
		_paint_bow(shape.at(2.13, 180.0), dark)
	elif _s.look.outfit == SideLook.Outfit.SILK and not _s.is_back and shape.is_seen(2.12, 24.0):
		_paint_pendant()


func _paint_bow(knot: Vector2, dark: Color) -> void:
	var sash := _s.colors[SidePalette.SASH]
	for end: Vector3 in [Vector3(-2.6, 9.0, 1.5), Vector3(2.2, 8.0, 1.5), Vector3(-5.0, -1.6, 2.3), Vector3(5.0, -1.6, 2.3)]:
		_brush.add(SideBrush.limb(knot, knot + Vector2(end.x, end.y), 1.1, end.z), sash)
	_brush.add(SideBrush.dot(knot, 1.8), dark)
	_brush.flush()


func _paint_pendant() -> void:
	var jade := shape.at(2.55, 24.0)
	var cord := PackedVector2Array([shape.at(2.12, 24.0), jade, jade + Vector2(0.0, 6.0)])
	_brush.line_around(cord, 1.0, 1.2)
	_brush.line(cord, _CORD, 1.0)
	_brush.draw(SideBrush.dot(jade, 2.1), _JADE)


func _paint_beads() -> void:
	const COUNT: int = 13
	for index: int in COUNT + 1:
		var share := float(index) / COUNT
		var mark := Vector2(0.02 + 0.92 * pow(sin(PI * share), 0.8), -52.0 + 104.0 * share)
		if shape.is_seen(mark.x, mark.y):
			_brush.add(SideBrush.dot(shape.at(mark.x, mark.y), 1.35), _s.colors[SidePalette.BEADS])
	_brush.flush(2.2)


# The chin darkens the collar.
func _paint_chin_shade() -> void:
	var all: Array[PackedVector2Array] = [outline]
	all.append_array(neck)
	var chin := SideBrush.ellipse(_s.at[SideRig.NECK] + Vector2(-1.0, 0.8), Vector2(10.0, 3.0 if _s.is_back else 4.6))
	for area: PackedVector2Array in SideBrush.join(all):
		_brush.canvas.push_clip(area)
		_brush.fill(chin, Color(SidePalette.CAST, 0.24))
		_brush.canvas.pop_clip(1)
