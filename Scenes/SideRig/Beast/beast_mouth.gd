class_name BeastMouth
extends RefCounted
## The mouth every head but the horse's shares. The upper lip is the lower
## edge of the muzzle; the lower lip starts in the same corner, so a shut
## mouth is one line and an open one parts from the corner.
## [codeblock]
## var mouth := BeastMouth.new(jaw * 0.6, Vector2(5, 4), upper, lower, chin)
## [/codeblock]

const HOLE := Color("7a2436")
const TONGUE := Color("e8868f")
const TOOTH := Color("fffaf0")
const TOOTH_LINE: float = 0.5
const _SHUT: float = 0.05
const _STEPS: int = 5

## From the corner to the tip of the muzzle.
var upper: PackedVector2Array
var lower: PackedVector2Array
var jaw: PackedVector2Array
var is_open: bool

var _hinge: Vector2
var _angle: float
var _hole := PackedVector2Array()


## `lower_lip` and `chin` as they lie when shut: along the lip to its tip,
## then round the chin to under the cheek.
func _init(angle: float, hinge: Vector2, upper_lip: PackedVector2Array, lower_lip: PackedVector2Array, chin: PackedVector2Array) -> void:
	_angle = angle
	_hinge = hinge
	is_open = angle > _SHUT
	upper = get_upper(upper_lip)
	lower = ShapeCanvas.smooth(PackedVector2Array([upper[0]]) + turned(lower_lip), _STEPS)
	jaw = lower + ShapeCanvas.smooth(PackedVector2Array([lower[-1]]) + turned(chin), _STEPS).slice(1)
	if is_open:
		# The opening is hollow at the front, not stretched like a skin.
		var rim := upper[-1].lerp(lower[-1], 0.5).lerp(upper[0], 0.24)
		var back := lower.duplicate()
		back.reverse()
		_hole = upper + ShapeCanvas.smooth(PackedVector2Array([upper[-1], rim, lower[-1]]), 4).slice(1, -1) + back


static func get_upper(upper_lip: PackedVector2Array) -> PackedVector2Array:
	return ShapeCanvas.smooth(upper_lip, _STEPS)


## With the jaw's turn.
func turned(points: PackedVector2Array) -> PackedVector2Array:
	return BeastCurve.turned(points, _angle, _hinge)


func paint_back(pen: BeastPen, line: float) -> void:
	if is_open:
		pen.ink(jaw, line)
		pen.ink(_hole, line)


## Teeth are Vector3(place along the lip 0..1, width, length).
func paint_inside(pen: BeastPen, tongue: float, top_teeth: PackedVector3Array, low_teeth: PackedVector3Array) -> void:
	if not is_open:
		return
	pen.fill(_hole, HOLE)
	pen.clip(_hole)
	var back := _at(lower, 0.12)
	var middle := _at(lower, 0.5)
	var front := _at(lower, 0.86)
	var rise := Vector2(0.0, -tongue).rotated(_angle)
	pen.fill(BeastCurve.soft([
		back + Vector2(0.0, 0.6), back.lerp(middle, 0.6) + rise, middle.lerp(front, 0.6) + rise, front + Vector2(0.6, -0.4).rotated(_angle),
		front + Vector2(0.0, 3.0), back + Vector2(0.0, 3.0),
	]), TONGUE)
	pen.unclip()
	for tooth: Vector3 in top_teeth:
		_paint_tooth(pen, upper, tooth, 1.0)
	for tooth: Vector3 in low_teeth:
		_paint_tooth(pen, lower, tooth, -1.0)


func paint_lips(pen: BeastPen, width: float) -> void:
	pen.line(upper, BeastPen.INK, width)
	if is_open:
		pen.line(lower, BeastPen.INK, width)


static func _at(lip: PackedVector2Array, share: float) -> Vector2:
	return lip[roundi(clampf(share, 0.0, 1.0) * (lip.size() - 1))]


# Never longer than the mouth is open there.
func _paint_tooth(pen: BeastPen, lip: PackedVector2Array, tooth: Vector3, way: float) -> void:
	var from := _at(lip, tooth.x - tooth.y / 2.0)
	var to := _at(lip, tooth.x + tooth.y / 2.0)
	var along := (to - from).normalized()
	var length := minf(tooth.z, _at(upper, tooth.x).distance_to(_at(lower, tooth.x)) * 0.78) * way
	pen.shape([from, from.lerp(to, 0.6) + Vector2(-along.y, along.x) * length, to], TOOTH, TOOTH_LINE)
