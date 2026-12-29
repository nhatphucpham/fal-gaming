class_name SideHairComb
extends RefCounted
## Many fine strands side by side, as one path: hair that grows out of the
## skin along a hairline, and hair combed to where it is tied.
## [codeblock]
## var roots := SideHairComb.comb("M8.5-18.9Q5-19 3-15", Vector2(-9, -23), 24)
## [/codeblock]


## `count` strands with their roots on `line`, all heading for `to`. Each
## starts `out` before the line and runs `reach` of the way, from one to the
## other; `half` is half its width in the middle, `bow` how far it is bent.
static func comb(line: String, to: Vector2, count: int, out: float = 0.35, reach := Vector2(0.08, 0.2), half: float = 0.12, bow: float = 0.06) -> String:
	var edge := SideOutline.read_shape(line)
	var path := ""
	for index: int in count:
		var root := _walk(edge, (index + 0.2 + 0.6 * _chance(index, 1)) / count)
		var way := to - root
		var from := root - way.normalized() * out * (0.35 + 0.65 * _chance(index, 2))
		var end := root + way * lerpf(reach.x, reach.y, _chance(index, 3))
		path += strand(from, (from + end) / 2.0 + way.orthogonal() * bow * (reach.y + 0.1), end, half * (0.6 + 0.4 * _chance(index, 4)))
	return path


## One strand, pointed at both ends.
static func strand(from: Vector2, bend: Vector2, end: Vector2, half: float) -> String:
	var side := (end - from).normalized().orthogonal() * half * 2.0
	var there := bend + side
	var back := bend - side
	return "M%.2f %.2fQ%.2f %.2f %.2f %.2fQ%.2f %.2f %.2f %.2fZ" % [from.x, from.y, there.x, there.y, end.x, end.y, back.x, back.y, from.x, from.y]


## A loose lock: strands from one root that part towards their ends.
static func lock(root: Vector2, bend: Vector2, end: Vector2, half: float, spread: float, count: int = 4) -> String:
	var path := ""
	var across := (end - root).normalized().orthogonal()
	for index: int in count:
		var share := float(index) / maxi(1, count - 1) - 0.5
		var stop := root.lerp(end, 1.0 - 0.3 * _chance(index, 5) * float(index != 1)) + across * share * spread
		path += strand(root + across * share * half, bend + across * share * (half + spread) * 0.6, stop, half * (0.55 + 0.45 * _chance(index, 6)))
	return path


static func _walk(edge: PackedVector2Array, share: float) -> Vector2:
	var length := 0.0
	for index: int in range(1, edge.size()):
		length += edge[index].distance_to(edge[index - 1])
	var left := length * share
	for index: int in range(1, edge.size()):
		var span := edge[index].distance_to(edge[index - 1])
		if left <= span and span > 0.0:
			return edge[index - 1].lerp(edge[index], left / span)
		left -= span
	return edge[-1]


# The same every time: a strand may not jump from frame to frame.
static func _chance(index: int, salt: int) -> float:
	return fposmod(sin(index * 12.9898 + salt * 78.233) * 43758.5453, 1.0)
