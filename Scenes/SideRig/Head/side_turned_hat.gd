class_name SideTurnedHat
extends RefCounted
## Hats made of rings round the head, like something turned on a lathe: one
## description is right in all four drawn views and from above. A new hat is
## one entry in `_make_all`, one in SideLook.Hat and a word.
## [codeblock]
## SideTurnedHat.find(SideLook.Hat.STRAW).paint(brush, colors, SideSpots.on_head(view))
## [/codeblock]


## A piece between a lowest and a highest ring.
class Layer:
	extends RefCounted
	## Height, radius, and how far ahead its middle is.
	var rings: Array[Vector3]
	var color: Color
	## One looks into it from above.
	var is_open: bool = false
	## Round something wider that goes on above it.
	var is_band: bool = false
	## Along its upper edge; none when transparent.
	var edging := Color.TRANSPARENT
	## How much higher its front is than its sides.
	var arch: float = 0.0
	## Heights of lines round it.
	var seams: Array[float] = []
	## Lines from bottom to top.
	var ribs: int = 0

	func _init(tone: Color, from_low_to_high: Array[Vector3]) -> void:
		color = tone
		rings = from_low_to_high


## A flat piece that sticks out, by its corners; on both sides when it has
## `is_paired`.
class Flap:
	extends RefCounted
	var corners: PackedVector3Array
	var color: Color
	var is_paired: bool

	func _init(tone: Color, points: PackedVector3Array, on_both_sides: bool) -> void:
		color = tone
		corners = points
		is_paired = on_both_sides


const _SIDES: int = 28
## Heads are narrower than they are long.
const _NARROW: float = 0.93
## Seen level, a ring still bends a little: down in front.
const _BEND: float = 0.07
const _STRAW := Color("e8c882")
const _BLACK := Color("2e2838")
const _GOLD := Color("efb93f")
const _RUBY := Color("c8322f")

var layers: Array[Layer] = []
var flaps: Array[Flap] = []
## Of a wreath, all round.
var flowers: Array[Color] = []
## Set in gold round it: height, radius of the hat there, degrees from ahead.
var jewels: Array[Vector3] = []
var has_straps: bool = false
## See SideBoardHat.
var has_board: bool = false
## Leaves the hair and its knots to be seen.
var is_bare_topped: bool = false
var _bobble := Color.TRANSPARENT

static var _all: Dictionary[SideLook.Hat, SideTurnedHat] = {}


static func find(hat: SideLook.Hat) -> SideTurnedHat:
	if _all.is_empty():
		_make_all()
	return _all.get(hat)


func paint_under(brush: SideBrush, colors: PackedColorArray, spots: SideSpots) -> void:
	_paint_flowers(brush, spots, false)
	for flap: Flap in flaps:
		_paint_flap(brush, spots, flap, false)
	if has_straps:
		_paint_straps(brush, colors, spots, false)
	if has_board:
		SideBoardHat.paint_beads(brush, spots, false)


func paint(brush: SideBrush, colors: PackedColorArray, spots: SideSpots, is_plain: bool) -> void:
	if has_straps:
		_paint_straps(brush, colors, spots, true)
	for layer: Layer in layers:
		_paint_layer(brush, colors, spots, layer, is_plain)
	if _bobble.a > 0.0:
		var top: Vector2 = spots.see.call(Vector3(-2.4, -29.6, 0.0))
		brush.draw(_get_wool(top, 3.4 * spots.size), _bobble, 2.2)
	for flap: Flap in flaps:
		_paint_flap(brush, spots, flap, true)
	_paint_flowers(brush, spots, true)
	if not is_plain:
		_paint_jewels(brush, spots)
	if has_board:
		SideBoardHat.paint_beads(brush, spots, true)
		SideBoardHat.paint_board(brush, spots)


# The outline of a ball of wool, in seven round tufts.
static func _get_wool(at: Vector2, radius: float) -> PackedVector2Array:
	const TUFTS: int = 7
	const STEPS: int = 5
	var out := PackedVector2Array()
	for index: int in TUFTS * STEPS:
		var turn := float(index) / STEPS
		out.append(at + Vector2.from_angle(TAU * turn / TUFTS) * radius * lerpf(0.84, 1.0, absf(sin(PI * turn))))
	return out


# Lines along its walls end where they turn away.
func _paint_layer(brush: SideBrush, colors: PackedColorArray, spots: SideSpots, layer: Layer, is_plain: bool) -> void:
	var parts: Array[PackedVector2Array] = []
	for index: int in range(1, layer.rings.size()):
		parts.append(AboveView.enclose(_see_ring(spots, layer.rings[index - 1], layer.arch) + _see_ring(spots, layer.rings[index], layer.arch)))
	var outline := AboveView.join(parts)
	var has_cut := layer.is_band and not spots.is_level()
	if has_cut:
		brush.canvas.push_cut(_get_top_over(spots, layer))
	brush.draw(outline, layer.color)
	if not is_plain:
		_paint_make(brush, spots, layer, outline)
	if has_cut:
		brush.canvas.pop_clip(1)
	if layer.is_open and spots.is_facing(Vector3.UP * -1.0):
		brush.draw(_see_ring(spots, layer.rings[-1], layer.arch), colors[SidePalette.HAIR], 1.8)
	if layer.edging.a > 0.0:
		var edge := _see_front(spots, layer.rings[-1], layer.arch)
		if not spots.is_level():
			edge = _see_ring(spots, layer.rings[-1], layer.arch)
			edge.append(edge[0])
		brush.trim(edge, SidePalette.INK, 3.4)
		brush.trim(edge, layer.edging, 2.0)


# What stands above a band, which hides the band's far side.
func _get_top_over(spots: SideSpots, band: Layer) -> PackedVector2Array:
	var points := _see_ring(spots, band.rings[-1], band.arch)
	for layer: Layer in layers:
		for ring: Vector3 in layer.rings:
			if ring.x < band.rings[-1].x:
				points.append_array(_see_ring(spots, ring, layer.arch))
	return AboveView.enclose(points)


# Its dark side, ribs and seams.
func _paint_make(brush: SideBrush, spots: SideSpots, layer: Layer, outline: PackedVector2Array) -> void:
	var dark := layer.color.lerp(SidePalette.INK, 0.34)
	brush.shade_edge(outline, layer.color.lerp(SidePalette.INK, 0.22), Vector2(2.4, -2.0))
	brush.canvas.push_clip(outline)
	for rib: int in layer.ribs:
		var angle := TAU * (rib + 0.5) / layer.ribs
		if spots.is_facing(Vector3(cos(angle), 0.0, sin(angle)) - Vector3(0.0, 0.6, 0.0)):
			var line := PackedVector2Array()
			for ring: Vector3 in layer.rings:
				line.append(_see(spots, ring, angle, layer.arch))
			brush.trim(line, dark, 0.8)
	for height: float in layer.seams:
		brush.trim(_see_front(spots, _get_ring_at(layer, height), layer.arch), dark, 0.9)
	brush.canvas.pop_clip(1)


func _get_ring_at(layer: Layer, height: float) -> Vector3:
	for index: int in range(1, layer.rings.size()):
		var low := layer.rings[index - 1]
		var high := layer.rings[index]
		if height <= low.x and height >= high.x:
			return low.lerp(high, (low.x - height) / maxf(0.01, low.x - high.x))
	return layer.rings[-1]


static func _see(spots: SideSpots, ring: Vector3, angle: float, arch: float) -> Vector2:
	# Its foot stays level.
	var raised := arch * maxf(0.0, cos(angle)) * clampf((-15.6 - ring.x) / 8.0, 0.0, 1.0)
	var at := Vector3(ring.z + ring.y * cos(angle), ring.x - raised, ring.y * sin(angle) * (_NARROW if spots.is_level() else 1.0))
	var seen: Vector2 = spots.see.call(at)
	return seen + Vector2(0.0, spots.get_lead(at) * _BEND) if spots.is_level() else seen


static func _see_ring(spots: SideSpots, ring: Vector3, arch: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in _SIDES:
		out.append(_see(spots, ring, TAU * index / _SIDES, arch))
	return out


# The half of it that is turned to us.
static func _see_front(spots: SideSpots, ring: Vector3, arch: float) -> PackedVector2Array:
	const STEPS: int = 14
	var to_us := atan2(spots.get_way(Vector3.BACK), spots.get_way(Vector3.RIGHT))
	var out := PackedVector2Array()
	for step: int in STEPS + 1:
		out.append(_see(spots, ring, to_us + lerpf(-PI / 2.0, PI / 2.0, float(step) / STEPS), arch))
	return out


func _paint_flap(brush: SideBrush, spots: SideSpots, flap: Flap, is_over: bool) -> void:
	const THICK := Vector3(0.0, 1.1, 0.0)
	for side: float in ([1.0, -1.0] if flap.is_paired else [1.0]):
		var points := PackedVector2Array()
		var middle := Vector3.ZERO
		for corner: Vector3 in flap.corners:
			var at := Vector3(corner.x, corner.y, corner.z * side)
			middle += at / flap.corners.size()
			points.append(spots.see.call(at))
			points.append(spots.see.call(at + THICK))
		if (spots.get_way(Vector3(middle.x, 0.0, middle.z)) > 0.0) == is_over:
			brush.draw(AboveView.enclose(points), flap.color)


func _paint_flowers(brush: SideBrush, spots: SideSpots, is_over: bool) -> void:
	const HEIGHT: float = -18.6
	const RADIUS: float = 11.2
	const LEAF := Color("6f9a4a")
	for index: int in flowers.size():
		var angle := TAU * index / flowers.size()
		var at := Vector3(-1.4 + RADIUS * cos(angle), HEIGHT, RADIUS * _NARROW * sin(angle))
		if (spots.get_lead(at) > spots.over) != is_over:
			continue
		var seen: Vector2 = spots.see.call(at)
		var size := (2.9 if index % 2 == 0 else 2.2) * spots.size
		brush.draw(SideBrush.ellipse(seen + Vector2(1.6, 1.2) * spots.size, Vector2(2.2, 1.2) * spots.size, 0.5, 8), LEAF, 1.8)
		brush.draw(SideBrush.blossom(seen, size * 1.16), flowers[index], 1.8)
		brush.fill(SideBrush.dot(seen, size * 0.36, 8), Color("ffe08a"))


func _paint_jewels(brush: SideBrush, spots: SideSpots) -> void:
	const EDGE_ON: float = 0.25
	const LARGE: float = 2.3
	const SMALL: float = 1.4
	const MIDDLE: float = -1.7
	for jewel: Vector3 in jewels:
		var angle := deg_to_rad(jewel.z)
		if spots.get_way(Vector3(cos(angle), 0.0, sin(angle))) < EDGE_ON:
			continue
		var at: Vector2 = spots.see.call(Vector3(MIDDLE + jewel.y * cos(angle), jewel.x, jewel.y * _NARROW * sin(angle)))
		var radius := (LARGE if is_zero_approx(jewel.z) else SMALL) * spots.size
		brush.draw(SideBrush.dot(at, radius, 12), _GOLD, 1.6)
		brush.fill(SideBrush.dot(at, radius * 0.55, 8), _RUBY)


# From the brim to under the chin, with a tassel on each.
func _paint_straps(brush: SideBrush, colors: PackedColorArray, spots: SideSpots, is_over: bool) -> void:
	const TASSEL := Color("f3e6c8")
	for side: float in [-1.0, 1.0]:
		if (spots.get_way(Vector3(0.5, 0.0, 1.0 * side)) > -0.3) != is_over:
			continue
		var line := SideBrush.curve(PackedVector2Array([spots.see.call(Vector3(-1.0, -23.0, 12.0 * side)), spots.see.call(Vector3(0.6, -11.0, 11.4 * side)), spots.see.call(Vector3(3.0, 1.6, 9.6 * side))]))
		brush.trim(line, SidePalette.INK, 2.4)
		brush.trim(line, colors[SidePalette.HAT], 1.1)
		brush.draw(SideBrush.limb(line[-1], line[-1] + Vector2(0.0, 5.0) * spots.size, 0.8, 1.7), TASSEL, 1.8)


static func _make_all() -> void:
	var cap := _add(SideLook.Hat.BASEBALL)
	cap.layers = [Layer.new(Color("3f6db0"), [Vector3(-15.4, 11.7, -1.6), Vector3(-21.0, 11.5, -1.8), Vector3(-25.4, 8.4, -1.9), Vector3(-27.4, 3.4, -1.9)])]
	cap.layers[0].ribs = 6
	cap.flaps = [Flap.new(Color("2f5288"), _make_visor(), false)]
	var knitted := _add(SideLook.Hat.BEANIE)
	knitted.layers = [Layer.new(Color("c8504a"), [Vector3(-16.0, 11.6, -1.6), Vector3(-22.0, 11.2, -2.0), Vector3(-26.6, 7.4, -2.2), Vector3(-28.2, 3.0, -2.3)]), Layer.new(Color("f1e2cd"), [Vector3(-14.8, 11.9, -1.6), Vector3(-19.0, 12.1, -1.7)])]
	knitted.layers[0].ribs = 10
	knitted.layers[1].ribs = 11
	knitted.layers[1].is_band = true
	knitted._bobble = Color("f1e2cd")
	var straw := _add(SideLook.Hat.STRAW)
	straw.layers = [
		Layer.new(_STRAW, [Vector3(-16.4, 20.5, -1.6), Vector3(-17.8, 13.0, -1.6)]), Layer.new(_STRAW, [Vector3(-17.4, 11.8, -1.6), Vector3(-24.0, 10.8, -1.7), Vector3(-26.4, 7.4, -1.7)]),
		Layer.new(Color("c8453c"), [Vector3(-17.4, 12.0, -1.6), Vector3(-20.0, 11.7, -1.6)]),
	]
	straw.layers[0].seams = [-16.8, -17.3]
	straw.layers[1].seams = [-21.8, -24.0]
	straw.layers[2].is_band = true
	var felt := _add(SideLook.Hat.FEDORA)
	felt.layers = [
		Layer.new(Color("6b5244"), [Vector3(-16.2, 16.8, -1.2), Vector3(-17.6, 12.0, -1.6)]), Layer.new(Color("6b5244"), [Vector3(-17.0, 11.6, -1.6), Vector3(-25.0, 10.2, -1.8), Vector3(-27.6, 7.0, -1.2)]),
		Layer.new(_BLACK, [Vector3(-17.0, 11.8, -1.6), Vector3(-20.2, 11.3, -1.6)]),
	]
	felt.layers[2].is_band = true
	var official := _add(SideLook.Hat.OFFICIAL)
	official.layers = [Layer.new(_BLACK, [Vector3(-15.0, 11.6, -1.6), Vector3(-24.0, 10.8, -1.8)]), Layer.new(_BLACK, [Vector3(-22.0, 8.6, -4.4), Vector3(-31.0, 7.4, -5.0)]), Layer.new(Color("d9a441"), [Vector3(-15.0, 11.8, -1.6), Vector3(-17.2, 11.7, -1.6)])]
	official.layers[2].is_band = true
	official.flaps = [Flap.new(_BLACK, PackedVector3Array([Vector3(-11.6, -19.4, 7.0), Vector3(-13.0, -21.8, 15.0), Vector3(-14.6, -22.0, 27.0), Vector3(-14.8, -18.4, 28.0), Vector3(-13.0, -17.8, 16.0), Vector3(-11.6, -17.6, 7.0)]), true)]
	_make_imperial()
	var flat := _add(SideLook.Hat.QUAI_THAO)
	flat.layers = [Layer.new(_STRAW, [Vector3(-20.4, 21.6, -1.6), Vector3(-25.4, 22.4, -1.6), Vector3(-26.8, 14.0, -1.6)])]
	flat.layers[0].seams = [-22.0, -26.0]
	flat.layers[0].ribs = 18
	flat.has_straps = true
	var halo := _add(SideLook.Hat.HALO)
	halo.layers = [Layer.new(Color("c8332e"), [Vector3(-15.6, 11.4, -1.6), Vector3(-18.6, 13.4, -1.8), Vector3(-21.0, 14.2, -2.2)])]
	halo.layers[0].is_open = true
	halo.layers[0].seams = [-16.6, -17.8, -19.0]
	halo.layers[0].arch = 9.0
	halo.layers[0].edging = Color("f3c35a")
	var wreath := _add(SideLook.Hat.WREATH)
	wreath.is_bare_topped = true
	for index: int in 10:
		wreath.flowers.append([Color("ff9fb8"), Color("fff6ea"), Color("ffcf5e")][index % 3])


# An emperor's: a cap banded with gold under a board with strings of beads.
static func _make_imperial() -> void:
	const ROUND: Array[float] = [90.0, -90.0]
	var hat := _add(SideLook.Hat.IMPERIAL)
	hat.has_board = true
	hat.layers = [
		Layer.new(_BLACK, [Vector3(-15.0, 11.6, -1.6), Vector3(-26.0, 9.2, -1.8)]),
		Layer.new(_GOLD, [Vector3(-15.0, 11.9, -1.6), Vector3(-17.4, 11.7, -1.6)]),
	]
	hat.layers[1].is_band = true
	for turn: float in ROUND:
		hat.jewels.append(Vector3(-20.6, 10.8, turn))


static func _make_visor() -> PackedVector3Array:
	const STEPS: int = 9
	var out := PackedVector3Array()
	for step: int in STEPS + 1:
		var angle := lerpf(-PI / 2.0, PI / 2.0, float(step) / STEPS)
		out.append(Vector3(5.6 + 13.6 * cos(angle), -16.4 + 1.6 * cos(angle), 9.4 * sin(angle)))
	return out


static func _add(hat: SideLook.Hat) -> SideTurnedHat:
	var out := SideTurnedHat.new()
	_all[hat] = out
	return out
