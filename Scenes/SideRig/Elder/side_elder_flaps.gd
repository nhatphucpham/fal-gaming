class_name SideElderFlaps
extends RefCounted
## The lower part of a coat: one cloth between its front and back flap,
## gathered in the sash.

var outline: PackedVector2Array

var _brush: SideBrush
var _s: SideSubject
var _dark: PackedVector2Array
var _light: PackedVector2Array
var _first := PackedVector2Array()
var _last := PackedVector2Array()


func _init(brush: SideBrush, subject: SideSubject, body: SideElderBody) -> void:
	const GROUND: float = -1.5
	_brush = brush
	_s = subject
	var open := absf(subject.frame.sine) if subject.frame.is_flat else absf(sin(deg_to_rad(subject.frame.turn_deg)))
	var front := subject.strands[SideStrands.TAIL_F]
	var back := subject.strands[SideStrands.TAIL_B]
	for index: int in front.size():
		var t := float(index) / (front.size() - 1)
		var middle := front[index].lerp(back[index], 0.5)
		var half := (front[index] - back[index]) / 2.0
		half.x += subject.frame.face * open * (body.across[0] + 0.2 + 1.4 * t)
		half.y *= 1.0 - open * 0.8
		_first.append(Vector2(middle.x + half.x, minf(GROUND, middle.y + half.y)))
		_last.append(Vector2(middle.x - half.x, minf(GROUND, middle.y - half.y)))
	var one := ShapeCanvas.smooth(_first, 4)
	var other := ShapeCanvas.smooth(_last, 4)
	_dark = one if _first[2].x < _last[2].x else other
	_light = other if _dark == one else one
	other.reverse()
	outline = one + _get_hem(0.0) + other
	if _light == one:
		_dark = ShapeCanvas.smooth(_last, 4)
	else:
		_light = ShapeCanvas.smooth(_last, 4)


## `lap`: cloth that lies on the thigh of a seated figure, or empty.
func paint(lap: PackedVector2Array) -> void:
	if not lap.is_empty():
		_brush.add(lap, _s.colors[SidePalette.COAT])
	var shade := _dark.duplicate()
	for index: int in range(_dark.size() - 1, -1, -1):
		shade.append(_dark[index].lerp(_light[index], 0.2 + 0.08 * sin(index * 0.5)))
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
	_brush.trim(_get_hem(1.2), _s.colors[SidePalette.GOLD], 1.4)
	_brush.canvas.pop_clip(1)


# The waving lower edge, `lift` above the real one.
func _get_hem(lift: float) -> PackedVector2Array:
	const STEPS: int = 10
	var end := _first.size() - 1
	var points := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		var low := _first[end].lerp(_last[end], t)
		var along := (low - _first[end - 2].lerp(_last[end - 2], t)).normalized()
		points.append(low + along * (1.6 * sin(t * PI) + 0.4 * sin(t * 13.0) - lift))
	return points
