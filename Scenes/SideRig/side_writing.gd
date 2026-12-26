class_name SideWriting
extends RefCounted
## The word a scholar writes ("Tâm", heart): its strokes, the keys that lead
## the brush along them and the ink they leave.
## [codeblock]
## var keys := SideWriting.make_keys()
## SideWriting.paint(brush, Transform2D(), 0.5)
## [/codeblock]

## Where the word's middle lies on the desk, and how flat it looks there.
const DESK := Transform2D(Vector2(0.62, 0.0), Vector2(-0.16, 0.4), Vector2(27.5, -42.4))
## From the brush's tip to the hand.
const HAND := Vector2(-3.4, -10.4)
const _INK := Color("2b2038")
const _FRAMES: int = 210
const _KEY_FRAMES: int = 3
## Path points between two strokes, brush lifted.
const _LIFTS: int = 8
const LIFT: float = 2.6


## A stroke, and the share of the word that is done when it starts and ends.
class Stroke:
	extends RefCounted
	var points: PackedVector2Array
	var from: float
	var to: float


static var _strokes: Array[Stroke] = []


static func _get_strokes() -> Array[Stroke]:
	if not _strokes.is_empty():
		return _strokes
	var bowl := PackedVector2Array()
	for index: int in 15:
		var angle := -0.7 - index / 14.0 * TAU * 0.98
		bowl.append(Vector2(0.4 + cos(angle) * 3.2, 3.4 + sin(angle) * 3.7))
	var lines: Array[PackedVector2Array] = [
		[Vector2(-15, -6.4), Vector2(-10, -7.4), Vector2(-4.4, -7.8)], [Vector2(-9.4, -7.4), Vector2(-9.6, 0), Vector2(-9.2, 7.2)], bowl,
		[Vector2(3.8, -0.6), Vector2(3.7, 4), Vector2(4, 6.6), Vector2(5.2, 6.6)], [Vector2(-2.2, -2.6), Vector2(0.6, -5.8), Vector2(3.4, -2.8)],
		[Vector2(7.6, -0.4), Vector2(7.7, 3), Vector2(7.6, 7.2)], [Vector2(7.7, 2.2), Vector2(9.6, -0.3), Vector2(11.2, 1.2), Vector2(11.2, 7.2)],
		[Vector2(11.3, 2.2), Vector2(13.2, -0.3), Vector2(14.8, 1.2), Vector2(14.9, 5.8), Vector2(16.6, 6.6)],
	]
	var count := 0
	for line: PackedVector2Array in lines:
		var stroke := Stroke.new()
		stroke.points = ShapeCanvas.smooth(line, 5)
		stroke.from = count
		stroke.to = count + stroke.points.size() - 1
		count = int(stroke.to) + _LIFTS
		_strokes.append(stroke)
	for stroke: Stroke in _strokes:
		stroke.from /= count - _LIFTS
		stroke.to /= count - _LIFTS
	return _strokes


## The brush's tip in the word when `share` is written; z how far it is
## lifted, 0..1.
static func get_tip(share: float) -> Vector3:
	var strokes := _get_strokes()
	for index: int in strokes.size():
		var stroke := strokes[index]
		if share <= stroke.to:
			if share >= stroke.from:
				var along := (share - stroke.from) / (stroke.to - stroke.from) * (stroke.points.size() - 1)
				var at := stroke.points[floori(along)].lerp(stroke.points[ceili(along)], fposmod(along, 1.0))
				return Vector3(at.x, at.y, 0.0)
			var before := strokes[index - 1]
			var part := (share - before.to) / (stroke.from - before.to)
			var over := before.points[-1].lerp(stroke.points[0], part)
			return Vector3(over.x, over.y, sin(PI * part))
	var end := strokes[-1].points[-1]
	return Vector3(end.x, end.y, 0.0)


## Keys for SideKeys: to the paper, then along every stroke, leaning
## further over as the word grows.
static func make_keys() -> Array:
	var aim := {"aim": SideRig.angle_of(-HAND)}
	var keys: Array = [[24, "io", {"sp": 11, "bd": 7, "hd": 12, "hF": {"at": _get_hand(0.0)}, "hB": Vector2(10.1, 15.7)}, aim]]
	var count := _FRAMES / _KEY_FRAMES
	for index: int in range(1, count + 1):
		var share := float(index) / count
		keys.append([_KEY_FRAMES, "l", {"word": share, "sp": lerpf(11.0, 21.0, share), "hx": 3.0 * share, "hF": {"at": _get_hand(share)}}, aim])
	return keys


static func _get_hand(share: float) -> Vector2:
	var tip := get_tip(share)
	return (DESK * Vector2(tip.x, tip.y) + HAND - Vector2(0.0, tip.z * LIFT)) * SideProps.SIZE


## The first `share` of the word, around (0, 0) of `place`.
static func paint(brush: SideBrush, place: Transform2D, share: float) -> void:
	var before := brush.canvas.transform
	brush.canvas.transform = before * place
	for stroke: Stroke in _get_strokes():
		var part := clampf((share - stroke.from) / (stroke.to - stroke.from), 0.0, 1.0)
		var done := stroke.points.slice(0, ceili(part * (stroke.points.size() - 1)) + 1)
		if share <= stroke.from or done.size() < 2:
			continue
		var left := PackedFloat32Array()
		var right := PackedFloat32Array()
		for index: int in done.size():
			var half := 1.15 - 0.5 * pow(float(index) / (stroke.points.size() - 1), 2.0)
			left.append(half)
			right.append(-half)
		brush.canvas.fill_strip(ShapeCanvas.offset(done, left), ShapeCanvas.offset(done, right), _INK)
	brush.canvas.transform = before
