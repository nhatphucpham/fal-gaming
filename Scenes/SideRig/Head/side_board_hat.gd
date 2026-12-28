class_name SideBoardHat
extends RefCounted
## The top of an emperor's cap: a board longer than the head, higher behind,
## with strings of beads from its front and back edge. The cap under it is a
## SideTurnedHat's.
## [codeblock]
## SideBoardHat.paint_beads(brush, spots, true)
## SideBoardHat.paint_board(brush, spots)
## [/codeblock]

const _FRONT: float = 14.6
const _BACK: float = -18.0
const _HALF: float = 11.4
const _FRONT_Y: float = -25.6
const _BACK_Y: float = -27.8
const _THICK: float = 2.0
const _LACQUER := Color("2e2838")
const _LINING := Color("9c2a2c")
const _GOLD := Color("efb93f")
const _BEADS: Array[Color] = [Color("f6efdc"), Color("c8322f"), Color("f6efdc"), Color("8fc9b0")]


static func paint_board(brush: SideBrush, spots: SideSpots) -> void:
	var top := _get_corners(spots, -_THICK)
	var low := _get_corners(spots, 0.0)
	brush.draw(AboveView.enclose(top + low), _GOLD)
	if spots.is_level():
		brush.fill(AboveView.enclose(top + _get_corners(spots, -_THICK * 0.45)), _LACQUER)
		return
	var middle := (top[0] + top[2]) / 2.0
	var inside := PackedVector2Array()
	for corner: Vector2 in top:
		inside.append(corner.lerp(middle, 0.12))
	brush.fill(top, _GOLD)
	brush.fill(inside, _LACQUER if spots.is_facing(Vector3.UP * -1.0) else _LINING)


## Those at the edge that is nearer to us, or those beyond the head.
static func paint_beads(brush: SideBrush, spots: SideSpots, is_over: bool) -> void:
	const STRINGS: int = 5
	for end: float in [_FRONT, _BACK]:
		if (spots.get_way(Vector3(signf(end), 0.0, 0.0)) > -0.05) != is_over:
			continue
		for index: int in STRINGS:
			_paint_string(brush, spots, Vector3(end * 0.94, _FRONT_Y if end > 0.0 else _BACK_Y, lerpf(-_HALF, _HALF, float(index) / (STRINGS - 1)) * 0.86))


static func _paint_string(brush: SideBrush, spots: SideSpots, from: Vector3) -> void:
	const LONG: float = 9.0
	var top: Vector2 = spots.see.call(from)
	var end: Vector2 = spots.see.call(from + Vector3(0.0, LONG, 0.0))
	brush.trim(PackedVector2Array([top, end]), SidePalette.INK, 2.5 * spots.size)
	for index: int in _BEADS.size():
		var at := top.lerp(end, (index + 1.0) / _BEADS.size())
		brush.fill(SideBrush.dot(at, 0.95 * spots.size, 6), _BEADS[index])


static func _get_corners(spots: SideSpots, lift: float) -> PackedVector2Array:
	return spots.see_all(PackedVector3Array([
		Vector3(_FRONT, _FRONT_Y + lift, -_HALF), Vector3(_FRONT, _FRONT_Y + lift, _HALF),
		Vector3(_BACK, _BACK_Y + lift, _HALF), Vector3(_BACK, _BACK_Y + lift, -_HALF),
	]))
