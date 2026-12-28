class_name BirdHeadHeron
extends BirdHead
## A heron's narrow head: a dagger of a beak and two loose crest feathers.
## [codeblock]
## # Made by BirdHead.make for kinds with head_id `heron`.
## [/codeblock]

## Lower and upper feather: [spread, length, thickness].
const _CREST: PackedVector3Array = [Vector3(0.0, 10.5, 1.0), Vector3(0.24, 8.6, 0.9)]


func get_skull() -> String:
	return "M-4.9 1Q-4.8-2.5-1-3.2Q2.8-3.1 5-.9Q5 1.4 2.8 2.4Q-.6 3.4-3.4 3.2Q-4.8 2.6-4.9 1"


func paint_back(pen: BeastPen) -> void:
	if not coat.has_crest:
		return
	for index: int in _CREST.size():
		var spread := _CREST[index].x
		var length := _CREST[index].y
		var points := PackedVector2Array([
			Vector2(-3.6, -0.6 + spread * 2.0), Vector2(-7.0 + spread * 3.0, -0.4 + spread * 5.0),
			Vector2(-3.6 - length * 0.72, 3.0 + spread * 6.0 + swing * 6.0), Vector2(-3.4 - length * 0.86, 5.8 + spread * 6.0 + swing * 9.0),
		])
		var thick := _CREST[index].z
		pen.shape(BeastTube.new(points, [0.8 * thick, 0.75 * thick, 0.55 * thick, 0.2], 4).outline, coat.head_shade if index == 1 else coat.head, line * 0.8)


func paint_front(pen: BeastPen) -> void:
	const CORNER := Vector2(3.6, 0.9)
	_paint_skull(pen, "M-6 2Q0 2.4 6 .8L6 6L-6 6", "")
	_paint_lower_beak(pen, "M3.6.7L17.6 1.4Q9 2.9 3.4 2.3", CORNER, 15.0, jaw * 0.28)
	pen.shape(BeastCurve.trace("M4-1.4Q9-.9 18.4 1.3Q10 1.5 3.6 1.1"), coat.beak, line * 0.8)
	pen.fill(BeastCurve.trace("M.9-.7L4.6-1.2L4.4.9Q2.4 1 .9-.7"), coat.lore)
	pen.line(BeastCurve.trace("M5.6-.4L8.6.2"), BeastPen.INK, 0.4)
	_paint_eye(pen, Vector2(1.0, -0.8))
