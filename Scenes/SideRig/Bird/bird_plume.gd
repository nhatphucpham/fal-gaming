class_name BirdPlume
extends RefCounted
## Feathers: leaves with a narrow root, painted in layers that share one ink
## line around them and are told apart by fine lines within. A feather is
## filled twice, in its line's colour and a little smaller in its own, which
## is much cheaper than clipping a line to it.
## [codeblock]
## var layer := BirdPlume.new()
## layer.add(BirdPlume.leaf(root, tip, 1.9, 0.6), coat.tail)
## layer.paint(pen, 1.0, coat.tail_edge)
## [/codeblock]

const EDGE: float = 0.27

var _feathers: Array[PackedVector2Array] = []
var _cores: Array[PackedVector2Array] = []
var _colors: PackedColorArray = []


## `blunt`: 1 ends round, near 0 in a point; `bow` bends it.
static func leaf(root: Vector2, tip: Vector2, radius: float, blunt: float = 0.55, bow: float = 0.0) -> BeastTube:
	const STEPS: int = 4
	var middle := root.lerp(tip, 0.55) + (tip - root).orthogonal() * -bow
	return BeastTube.new([root, middle, tip], [radius * 0.6, radius, radius * blunt], STEPS)


## A single feather with a fine line `edge` wide inside its rim.
static func paint_one(pen: BeastPen, feather: BeastTube, color: Color, edge_color: Color, edge: float = EDGE) -> void:
	pen.fill(feather.outline, edge_color)
	pen.fill(_get_core(feather, edge), color)


func add(feather: BeastTube, color: Color) -> void:
	add_shape(feather.outline, _get_core(feather, EDGE), color)


## `core`: the feather without its rim.
func add_shape(feather: PackedVector2Array, core: PackedVector2Array, color: Color) -> void:
	_feathers.append(feather)
	_cores.append(core)
	_colors.append(color)


## The first one added lies lowest.
func paint(pen: BeastPen, line: float, edge_color: Color) -> void:
	for feather: PackedVector2Array in _feathers:
		pen.ink(feather, line)
	for index: int in _feathers.size():
		pen.fill(_feathers[index], edge_color)
		pen.fill(_cores[index], _colors[index])


static func _get_core(feather: BeastTube, edge: float) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in feather.size():
		var share := 1.0 - edge / feather.radii[index]
		if share > 0.0:
			left.append(feather.at(index, share))
			right.append(feather.at(index, -share))
	right.reverse()
	return left + right
