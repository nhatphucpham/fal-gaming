class_name AboveHat
extends RefCounted
## Hats and horns seen from above, built of rings round the head: a cone of
## straw is a rim and a point, a crown a ring one looks into.
## [codeblock]
## AboveHat.new(subject, head).paint()
## [/codeblock]

const _STRAW := Color("e2bf78")
const _IRON := Color("8f9bb0")
const _IRON_LIGHT := Color("d5dce8")
const _IRON_DARK := Color("5f6a84")
const _FEATHER := Color("c9793a")
const _FEATHER_TIP := Color("f3e3bd")
const _RUBY := Color("d8452f")
const _HORN := Color("efe0c0")
const _LEAF := Color("6f9a4a")
const _INSIDE := Color("6e4048")

var _a: AboveSubject
var _s: SideSubject
var _brush: SideBrush
var _view: AboveView
var _head: AboveHead
var _hat: SideLook.Hat


func _init(subject: AboveSubject, head: AboveHead) -> void:
	_a = subject
	_s = subject.s
	_brush = subject.brush
	_view = subject.view
	_head = head
	_hat = _s.look.hat


## What stands behind the head.
func paint_under() -> void:
	if SideTurnedHat.find(_hat) != null:
		SideTurnedHat.find(_hat).paint_under(_brush, _s.colors, _head.get_spots())
	if _hat == SideLook.Hat.FEATHER:
		for side: float in [-1.0, 1.0]:
			_paint_feather(PackedVector3Array([Vector3(-4, -27, 2 * side), Vector3(-11, -40, 6 * side), Vector3(-24, -46, 9 * side), Vector3(-36, -40, 11 * side)]))


## Hoods and guards go round the face and leave it open.
func has_opening() -> bool:
	return _hat in [SideLook.Hat.KERCHIEF, SideLook.Hat.HOOD, SideLook.Hat.IRON]


func paint() -> void:
	if SideTurnedHat.find(_hat) != null:
		SideTurnedHat.find(_hat).paint(_brush, _s.colors, _head.get_spots(), _s.is_plain)
		return
	match _hat:
		SideLook.Hat.NONE:
			_paint_race()
			_paint_band()
		SideLook.Hat.CONE:
			_paint_cone()
		SideLook.Hat.WIZARD:
			_paint_wizard()
		SideLook.Hat.CAP:
			_paint_drum(-15.0, -27.6, 11.2, 9.8, _s.colors[SidePalette.HAT], Color.TRANSPARENT)
			_paint_jewel(Vector3(10.6, -20.0, 0.0), _s.colors[SidePalette.JADE])
		SideLook.Hat.RICH_CAP:
			_paint_drum(-15.6, -30.0, 11.6, 10.4, _s.colors[SidePalette.HAT] if _s.frame.body.head != SideBody.Head.STOUT else Color("34264a"), _s.colors[SidePalette.GOLD])
			_paint_jewel(Vector3(11.4, -19.6, 0.0), _s.colors[SidePalette.JADE])
			_brush.draw(_head.ball(Vector3(-1.4, -31.0, 0.0), Vector3(2.0, 1.8, 2.0)), _RUBY)
		SideLook.Hat.TURBAN:
			_paint_turban()
		SideLook.Hat.KERCHIEF:
			_paint_hood(_s.colors[SidePalette.HAT], false)
		SideLook.Hat.HOOD:
			_paint_hood(_s.colors[SidePalette.COAT_DARK], true)
		SideLook.Hat.CROWN:
			_paint_crown()
		SideLook.Hat.HELM, SideLook.Hat.FEATHER, SideLook.Hat.IRON:
			_paint_helm()


# Round the head: `y` high, this wide, its middle over the skull's.
func _ring(y: float, radius: float, sides: int = 22, middle: float = -1.6) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in sides:
		var way := Vector2.from_angle(TAU * index / sides) * radius
		points.append(_head.project(Vector3(middle + way.x * 1.04, y, way.y)))
	return points


func _is_seen_from_top() -> bool:
	return -_a.solid.head.basis.y.dot(_view.out) > 0.0


func _paint_cone() -> void:
	const RIM: float = 21.0
	const RIM_Y: float = -15.0
	const TOP := Vector3(-1.6, -36.6, 0.0)
	var rim := _ring(RIM_Y, RIM, 30)
	var tip := _head.project(TOP)
	var hat := AboveView.enclose(rim + PackedVector2Array([tip]))
	var dark := SideStoutTones.deepen(_STRAW, 0.24)
	_brush.draw(hat, _STRAW)
	if _s.is_plain:
		return
	_a.shade(hat, SideStoutTones.deepen(_STRAW, 0.18), Vector2(5.0, -4.0))
	if not _is_seen_from_top():
		_brush.line(rim, SideBrush.INK, 1.2, true)
		return
	_brush.canvas.push_clip(hat)
	for index: int in range(0, 30, 3):
		_brush.trim(PackedVector2Array([tip, rim[index]]), dark, 0.8)
	for share: float in [0.3, 0.55, 0.8]:
		_brush.line(_ring(lerpf(TOP.y, RIM_Y, share), RIM * share, 24), dark, 0.7, true)
	_brush.canvas.pop_clip(1)
	_brush.fill(SideBrush.dot(tip, 1.2, 8), dark)


func _paint_wizard() -> void:
	var color := _s.colors[SidePalette.HAT]
	var brim := AboveView.enclose(_ring(-17.0, 21.0, 28))
	_brush.draw(brim, color)
	_a.shade(brim, _s.colors[SidePalette.HAT_DARK], Vector2(4.0, -3.0))
	var bends: Array[Vector3] = [Vector3(-1.6, -21.4, 10.4), Vector3(-2.4, -29.0, 7.8), Vector3(-7.0, -38.0, 4.8), Vector3(-15.0, -42.0, 2.6), Vector3(-22.0, -38.0, 0.6)]
	_brush.draw(AboveView.enclose(_ring(-18.0, 11.6) + _ring(-21.4, 10.6)), _s.colors[SidePalette.GOLD], 2.0)
	var pieces: Array[PackedVector2Array] = []
	for index: int in range(1, bends.size()):
		pieces.append(AboveView.enclose(_ring(bends[index - 1].y, bends[index - 1].z, 16, bends[index - 1].x) + _ring(bends[index].y, bends[index].z, 16, bends[index].x)))
	var point := AboveView.join(pieces)
	_brush.draw(point, color)
	_a.shade(point, _s.colors[SidePalette.HAT_DARK])
	_brush.trim(PackedVector2Array([_head.project(Vector3(3.0, -24.0, 5.0)), _head.project(Vector3(-2.0, -34.0, 3.6))]), _s.colors[SidePalette.HAT_LIGHT], 1.1)


# A stiff cap with a flat top; `border` round its foot.
func _paint_drum(low: float, high: float, foot: float, top: float, color: Color, border: Color) -> void:
	var walls := AboveView.enclose(_ring(low, foot) + _ring(high, top))
	var lid := AboveView.enclose(_ring(high, top))
	_brush.draw(walls, color)
	_a.shade(walls, SideStoutTones.deepen(color, 0.3))
	if border.a > 0.0:
		var band := AboveView.enclose(_ring(low, foot + 0.4) + _ring(low - 3.6, foot))
		_brush.canvas.push_cut(AboveView.enclose(_ring(low - 3.6, foot) + _ring(high, top)))
		_brush.draw(band, border, 2.0)
		_brush.canvas.pop_clip(1)
	if _s.is_plain or not _is_seen_from_top():
		return
	_brush.fill(lid, color.lerp(Color.WHITE, 0.1))
	_brush.line(lid, SideBrush.INK, 1.1, true)
	_brush.trim(PackedVector2Array([_head.project(Vector3(-1.6 + top, high, 0.0)), _head.project(Vector3(-1.6 - top, high, 0.0))]), SideStoutTones.deepen(color, 0.35), 0.9)


func _paint_jewel(at: Vector3, color: Color) -> void:
	if _s.is_plain or (_a.solid.head.basis.x).dot(_view.out) < -0.1:
		return
	_brush.draw(_head.ball(at, Vector3(0.9, 1.9, 1.7)), color, 2.0)


func _paint_turban() -> void:
	var color := _s.colors[SidePalette.HAT]
	var roll := AboveView.enclose(_ring(-15.0, 11.4) + _ring(-18.0, 12.6) + _ring(-21.6, 11.4))
	_brush.draw(roll, color)
	_a.shade(roll, SideStoutTones.deepen(color, 0.3))
	if _s.is_plain:
		return
	for radius: float in [10.6, 8.8]:
		_brush.line(_ring(-22.0 - (10.6 - radius), radius), SideStoutTones.deepen(color, 0.32), 1.0, true)
	var hole := _ring(-22.6, 6.8)
	_brush.fill(hole, _s.colors[SidePalette.HAIR])
	_brush.line(hole, SideBrush.INK, 1.1, true)
	_brush.trim(_ring(-21.4, 11.2).slice(1, 5), _s.colors[SidePalette.HAT_LIGHT], 1.2)


# Cloth over all the hair and down to the shoulders.
func _paint_hood(color: Color, is_deep: bool) -> void:
	const HALF := Vector3(12.2, 12.2, 11.8)
	const AT := Vector3(-1.6, -13.4, 0.0)
	var cap := _head.ball(AT, HALF)
	var low := _head.ball(Vector3(-4.6, -3.6, 0.0), Vector3(8.6, 7.6, 11.4) if is_deep else Vector3(7.4, 5.0, 8.4))
	_head.lay_cap(AboveView.join([cap, low]), AboveHead.HOOD, AT, HALF, color)
	if _s.is_plain:
		return
	var fold := PackedVector3Array([AboveHead.on_ball(Vector2(0, 28)), AboveHead.on_ball(Vector2(0, 60)), AboveHead.on_ball(Vector2(180, 78)), AboveHead.on_ball(Vector2(180, 40))])
	var tone := color.lerp(Color.WHITE, 0.22)
	for aside: float in [70.0, -70.0]:
		_brush.trim(ShapeCanvas.smooth(_head.wrap_round(PackedVector3Array([AboveHead.on_ball(Vector2(aside, 40)), AboveHead.on_ball(Vector2(aside * 1.5, 48)), AboveHead.on_ball(Vector2(aside * 2.0, 30))]), AT, HALF), 4), tone, 1.0)
	if not is_deep:
		# The beak an old woman folds over her brow.
		var beak := _head.wrap_round(PackedVector3Array([AboveHead.on_ball(Vector2(-50, 22)), AboveHead.on_ball(Vector2(0, 12)), AboveHead.on_ball(Vector2(50, 22)), AboveHead.on_ball(Vector2(0, 52))]), AT, HALF)
		if not beak.is_empty():
			_brush.draw(beak, color.lerp(Color.WHITE, 0.08), 1.8)
	_brush.trim(_head.wrap_round(fold, AT, HALF), color.lerp(SidePalette.INK, 0.4), 1.0)


func _paint_crown() -> void:
	const POINTS: int = 7
	const FOOT: float = -17.0
	var gold := SideTrims.GOLD
	var inner := AboveView.enclose(_ring(-20.6, 11.0))
	var spikes: Array[PackedVector2Array] = []
	for index: int in POINTS:
		var angle := TAU * index / POINTS
		var spot := func(turn: float, y: float, radius: float) -> Vector2:
			var way := Vector2.from_angle(angle + turn) * radius
			return _head.project(Vector3(-1.6 + way.x, y, way.y))
		spikes.append(PackedVector2Array([spot.call(-0.44, FOOT, 11.4), spot.call(-0.44, -21.0, 11.8), spot.call(0.0, -29.0, 13.4), spot.call(0.44, -21.0, 11.8), spot.call(0.44, FOOT, 11.4)]))
	# Those behind the head first; one sees their inside.
	for index: int in POINTS:
		var way := _a.solid.head.basis * Vector3(cos(TAU * index / POINTS), 0.0, sin(TAU * index / POINTS))
		if way.dot(_view.out) < 0.0:
			_brush.draw(spikes[index], gold.darkened(0.2), 2.4)
			_brush.draw(SideBrush.dot(spikes[index][2], 1.3, 8), SideTrims.WHITE, 1.6)
	_brush.fill(inner, _s.colors[SidePalette.HAIR])
	for index: int in POINTS:
		var way := _a.solid.head.basis * Vector3(cos(TAU * index / POINTS), 0.0, sin(TAU * index / POINTS))
		if way.dot(_view.out) >= 0.0:
			_brush.draw(spikes[index], gold, 2.4)
			_brush.draw(SideBrush.dot(spikes[index][2], 1.3, 8), SideTrims.WHITE, 1.6)
			if index % 2 == 0:
				_brush.fill(SideBrush.dot((spikes[index][1] + spikes[index][3] + spikes[index][2]) / 3.0, 1.2, 8), _RUBY)


func _paint_helm() -> void:
	const AT := Vector3(-1.8, -16.0, 0.0)
	const HALF := Vector3(13.0, 13.2, 12.0)
	var gold := _s.colors[SidePalette.GOLD]
	if _hat == SideLook.Hat.IRON:
		var guard := AboveView.enclose(_ring(-15.0, 12.6) + _ring(-1.0, 13.6, 20, -5.0))
		var edges: Array[PackedVector2Array] = []
		var window := _head.open_window(AboveHead.HOOD, AT, HALF, edges)
		if not window.is_empty():
			_brush.canvas.push_cut(window)
		_brush.draw(guard, _IRON_DARK)
		for y: float in [-10.0, -5.0]:
			_brush.line(_ring(y, 13.4, 20, -3.0), _IRON, 0.8, true)
		if not window.is_empty():
			_brush.canvas.pop_clip(1)
	# The dome over its border.
	var dome := AboveView.join([_head.ball(Vector3(-1.8, -18.0, 0.0), Vector3(12.0, 11.4, 11.4)), AboveView.enclose(_ring(-16.0, 12.4))])
	var foot := AboveView.enclose(_ring(-14.0, 12.8) + _ring(-17.8, 12.6))
	_brush.draw(foot, gold)
	_brush.canvas.push_cut(_front_cut())
	_brush.draw(dome, _IRON if not _s.is_plain else _s.colors[SidePalette.STEEL])
	_a.shade(dome, _IRON_DARK, Vector2(3.6, -3.4))
	_brush.canvas.pop_clip(1)
	if _s.is_plain:
		return
	for turn: float in [40.0, 90.0, 140.0, -40.0, -90.0, -140.0]:
		var rib := PackedVector3Array([AboveHead.on_ball(Vector2(turn, 10)), AboveHead.on_ball(Vector2(turn, 40)), AboveHead.on_ball(Vector2(turn, 80))])
		_brush.trim(_head.wrap_round(rib, Vector3(-1.8, -18.0, 0.0), Vector3(12.0, 11.4, 11.4)), _IRON_DARK, 0.8)
	var crown := _head.project(Vector3(-1.8, -29.6, 0.0))
	_brush.trim(ShapeCanvas.smooth(PackedVector2Array([crown + Vector2(4.0, -1.0), crown + Vector2(7.4, 1.6), crown + Vector2(8.6, 5.0)]), 4), _IRON_LIGHT, 1.5)
	if _hat == SideLook.Hat.HELM:
		var plume := _view.project_all(PackedVector3Array([_on_head(Vector3(-1, -30, 0)), _on_head(Vector3(-6, -37, 0)), _on_head(Vector3(-14, -38, 0)), _on_head(Vector3(-22, -31, 0))]))
		var wide := func(t: float) -> float: return 0.8 + 3.0 * sin(PI * pow(t, 0.7) * 0.96)
		_brush.draw(SideBrush.band(plume, wide, wide).get_outline(), _RUBY)
	_brush.draw(_head.ball(Vector3(-1.8, -30.0, 0.0), Vector3(2.4, 1.8, 2.4)), gold)
	_paint_jewel(Vector3(10.8, -17.0, 0.0), _RUBY)


func _on_head(point: Vector3) -> Vector3:
	return _a.solid.head * point


# The border that shows under the dome on the side turned to us.
func _front_cut() -> PackedVector2Array:
	var low := _ring(-14.0, 12.8)
	var high := _ring(-17.8, 12.6)
	var out := AboveView.enclose(low + high)
	var dome := AboveView.enclose(high)
	for part: PackedVector2Array in Geometry2D.clip_polygons(out, dome):
		if not Geometry2D.is_polygon_clockwise(part):
			return part
	return PackedVector2Array([Vector2.ZERO, Vector2(0.01, 0.0), Vector2(0.0, 0.01)])


func _paint_feather(points: PackedVector3Array) -> void:
	var line := PackedVector2Array()
	for point: Vector3 in points:
		line.append(_head.project(point))
	line = SideBrush.curve(line)
	var wide := func(t: float) -> float: return 0.7 + 1.6 * sin(PI * minf(1.0, t * 0.9 + 0.05))
	_brush.draw(SideBrush.band(line, wide, wide).get_outline(), _FEATHER)
	_brush.trim(line.slice(int(line.size() * 0.72)), _FEATHER_TIP, 2.2)


func _paint_band() -> void:
	if not _s.look.has_headband or _s.is_plain:
		return
	var low := _ring(-15.4, 11.5)
	var high := _ring(-18.6, 11.5)
	var band := AboveView.enclose(low + high)
	_brush.canvas.push_cut(AboveView.enclose(high))
	_brush.draw(band, _s.colors[SidePalette.RIBBON], 2.2)
	_brush.canvas.pop_clip(1)


# Ears, horns or leaves on a bare head.
func _paint_race() -> void:
	var race := _s.look.race
	for side: float in [-1.0, 1.0]:
		match race:
			SideLook.Race.WOLF, SideLook.Race.FOX:
				var ear := PackedVector2Array([_head.project(Vector3(1.6, -21.6, 3.4 * side)), _head.project(Vector3(-3.0, -33.0, 7.4 * side)), _head.project(Vector3(-5.4, -20.0, 9.4 * side)), _head.project(Vector3(-0.6, -19.0, 9.0 * side))])
				_brush.draw(AboveView.enclose(ear), _s.colors[SidePalette.SKIN])
				_brush.fill(PackedVector2Array([_head.project(Vector3(0.8, -22.4, 5.0 * side)), _head.project(Vector3(-2.4, -30.4, 7.6 * side)), _head.project(Vector3(-2.0, -21.6, 8.6 * side))]), _INSIDE)
			SideLook.Race.DEMON:
				_paint_horn(PackedVector3Array([Vector3(2.0, -21.0, 6.6 * side), Vector3(3.6, -25.6, 11.6 * side), Vector3(1.0, -34.0, 13.6 * side)]))
			SideLook.Race.DRAGON:
				_paint_horn(PackedVector3Array([Vector3(0.0, -21.6, 5.0 * side), Vector3(-6.0, -28.6, 7.6 * side), Vector3(-14.0, -34.0, 9.4 * side)]))
			SideLook.Race.WOOD:
				var leaf := _view.project_all(PackedVector3Array([_on_head(Vector3(-1.0, -22.0, 1.4 * side)), _on_head(Vector3(-3.0, -27.0, 5.0 * side)), _on_head(Vector3(-2.0, -31.0, 9.4 * side))]))
				var wide := func(t: float) -> float: return 0.3 + 2.4 * sin(PI * t)
				_brush.draw(SideBrush.band(leaf, wide, wide).get_outline(), _LEAF, 2.2)


func _paint_horn(points: PackedVector3Array) -> void:
	const ROOT: float = 2.4
	const TIP: float = 0.3
	for index: int in range(1, points.size()):
		var from := lerpf(ROOT, TIP, (index - 1.0) / (points.size() - 1))
		_brush.add(_view.limb(_on_head(points[index - 1]), _on_head(points[index]), from, lerpf(ROOT, TIP, float(index) / (points.size() - 1))), _HORN)
	_brush.flush()
