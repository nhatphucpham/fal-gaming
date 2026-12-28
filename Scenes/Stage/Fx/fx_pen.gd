class_name FxPen
extends RefCounted
## Draws the shapes effects are made of on a ShapeCanvas: flames, puffs,
## stars, streaks, bolts, crescents, glows. Everything one layer paints ends
## in one draw call. All chance comes from `rnd`, so an effect looks the
## same whenever its moment comes back.
## [codeblock]
## pen.begin(Transform2D(0.0, at), 1.0)
## pen.glow(Vector2.ZERO, 40.0, Color.ORANGE, 0.6)
## pen.canvas.commit(get_canvas_item())
## [/codeblock]

const INK := FxPalette.INK
## How far a curve may stray, in soft edges (one screen pixel each).
## Small: films are looked at closely, and quality goes before cost there.
const STRAY: float = 0.2

## Moves all of `rnd`, so that the same effect falls out another way.
static var _seed: float = 0.0
static var _circles: Dictionary[int, PackedVector2Array] = {}

var canvas := ShapeCanvas.new()
## Multiplies every colour.
var alpha: float = 1.0

var _home := Transform2D()
var _pixels: float = 1.0


## Gets ready to paint on `layer`, edges as soft as a pixel of the screen.
func fit(layer: CanvasItem) -> void:
	set_pixels(absf((layer.get_viewport().get_final_transform() * layer.get_global_transform_with_canvas()).get_scale().y))


## `pixels`: how many screen pixels a unit outside `begin` has.
func set_pixels(pixels: float) -> void:
	_pixels = maxf(pixels, 0.01)
	canvas.feather = 1.0 / _pixels
	canvas.tolerance = STRAY / _pixels


## What follows is painted in the space of `home`, with the chance of `seed`.
func begin(home: Transform2D, opacity: float, seed: float = 0.0) -> void:
	_seed = seed
	_home = home
	alpha = opacity
	canvas.transform = home


## Moves on from `begin`'s space, until the next `at` or `home`.
func at(place: Vector2, turn: float = 0.0, size: Vector2 = Vector2.ONE) -> void:
	canvas.transform = _home * Transform2D(turn, size, 0.0, place)


func home() -> void:
	canvas.transform = _home


func fill(points: PackedVector2Array, color: Color) -> void:
	canvas.fill(points, _faded(color))


func strip(left: PackedVector2Array, right: PackedVector2Array, color: Color) -> void:
	canvas.fill_strip(left, right, _faded(color))


func line(points: PackedVector2Array, color: Color, width: float, is_closed: bool = false) -> void:
	if width > 0.02:
		canvas.stroke(points, is_closed, _faded(color), width)


## A shape with ink around it.
func inked(points: PackedVector2Array, color: Color, width: float, ink: Color = INK) -> void:
	canvas.stroke_behind(points, _faded(ink), width)
	canvas.fill(points, _faded(color))


func rect(area: Rect2, color: Color) -> void:
	fill(PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]), color)


func dot(center: Vector2, radius: float, color: Color) -> void:
	if radius > 0.05:
		oval(center, Vector2(radius, radius), color)


func oval(center: Vector2, radius: Vector2, color: Color) -> void:
	if radius.x > 0.05 and radius.y > 0.02:
		canvas.fill(Transform2D(0.0, radius, 0.0, center) * _circle(_sides(maxf(radius.x, radius.y))), _faded(color))


## A ring; its line is as wide all round, or, when it `is_lying` on the
## ground, thinner where it is seen from the side. `from` and `to` are parts
## of the turn.
func hoop(center: Vector2, radius: Vector2, width: float, color: Color, from: float = 0.0, to: float = 1.0, is_lying: bool = false) -> void:
	if width <= 0.02 or radius.x <= 0.1 or to <= from:
		return
	var steps := maxi(roundi(_sides(radius.x) * 1.5 * (to - from)), 3)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var half := Vector2(width, width * radius.y / radius.x if is_lying else width) / 2.0
	var within := (radius - half).max(Vector2.ZERO)
	for step: int in steps + 1:
		var way := Vector2.from_angle(TAU * lerpf(from, to, float(step) / steps))
		outer.append(center + way * (radius + half))
		inner.append(center + way * within)
	strip(outer, inner, color)


## Light that fades outwards, bright only near its middle; `flat` squashes
## it.
func glow(center: Vector2, radius: float, color: Color, strength: float, flat: float = 1.0) -> void:
	haze(center, radius, lit(color), strength, flat)


## Like glow, for what is no light: mist, a shadow.
func haze(center: Vector2, radius: float, color: Color, strength: float, flat: float = 1.0) -> void:
	# Three cones, one on the other, fall off like the design's glow.
	const CONES: PackedVector2Array = [Vector2(1.0, 0.22), Vector2(0.72, 0.34), Vector2(0.45, 0.7)]
	var density := clampf(strength, 0.0, 1.0) * alpha
	if density <= 0.004 or radius <= 0.0:
		return
	var before := canvas.transform
	canvas.transform = before * Transform2D(0.0, Vector2(1.0, flat), 0.0, center)
	for cone: Vector2 in CONES:
		canvas.fill_glow(Vector2.ZERO, radius * cone.x, Color(color, density * cone.y))
	canvas.transform = before


## `color` as light: it adds to what is behind it, so it comes out paler
## than paint of that colour would.
static func lit(color: Color) -> Color:
	const BEHIND: float = 0.35
	return color.lerp(Color(1, 1, 1, color.a), BEHIND)


func star(center: Vector2, radius: float, points: int, waist: float, turn: float, color: Color) -> void:
	if radius <= 0.1:
		return
	var outline := PackedVector2Array()
	for index: int in points * 2:
		outline.append(center + Vector2.from_angle(turn + PI * index / points) * radius * (waist if index % 2 else 1.0))
	fill(outline, color)


## A splinter of light from a sharp tail to a sharp tip at `from + way`,
## `half` thick near the tip.
func streak(from: Vector2, way: Vector2, half: float, color: Color) -> void:
	if half <= 0.02 or way.length_squared() < 0.01:
		return
	var side := way.normalized().orthogonal() * half
	var belly := from + way * 0.7
	strip(PackedVector2Array([from, belly - side, from + way]), PackedVector2Array([from, belly + side, from + way]), color)


## Smoke, dust, fire balls: `puffs` (x, y, radius) share one line around
## the whole heap and catch the light on their upper left.
func heap(puffs: PackedVector3Array, ink: Color, dark: Color, light: Color, width: float = 2.4) -> void:
	if ink.a > 0.0:
		for puff: Vector3 in puffs:
			if puff.z > 0.15:
				dot(Vector2(puff.x, puff.y), puff.z + minf(width / 2.0, puff.z * 0.5), ink)
	for puff: Vector3 in puffs:
		if puff.z > 0.15:
			dot(Vector2(puff.x, puff.y), puff.z, dark)
	if light.a > 0.0:
		for puff: Vector3 in puffs:
			if puff.z > 0.15:
				dot(Vector2(puff.x - puff.z * 0.2, puff.y - puff.z * 0.26), puff.z * 0.64, light)


## One tongue of fire: a round root, a sharp tip, waves running up it.
func tongue(root: Vector2, tall: float, half: float, phase: float, lean: float, color: Color, grown: float = 0.0) -> void:
	const STEPS: int = 8
	if tall < 0.5 or half <= 0.05:
		return
	var bottom := root + Vector2(0, half * 0.55 + grown)
	var left := PackedVector2Array([bottom, root + Vector2(-half * 0.45 - grown, half * 0.42 + grown)])
	var right := PackedVector2Array([bottom, root + Vector2(half * 0.45 + grown, half * 0.42 + grown)])
	for step: int in STEPS + 1:
		var s := float(step) / STEPS
		var x := root.x + lean * tall * pow(s, 1.6) + sin(phase - s * 4.4) * half * 0.62 * s
		var wide := half * pow(1.0 - s, 0.8) * (0.62 + 1.2 * sqrt(s)) + grown * (1.0 - s * 0.7)
		var y := root.y - tall * s - (grown * 1.6 if step == STEPS else 0.0)
		left.append(Vector2(x - wide, y))
		right.append(Vector2(x + wide, y))
	strip(ShapeCanvas.smooth(left, 2), ShapeCanvas.smooth(right, 2), color)


## Many tongues of one fire. Each: [x, tall, half, phase, lean].
func blaze(tongues: Array[PackedFloat32Array], y: float, colors: PackedColorArray, ink: float = 1.1) -> void:
	for flame: PackedFloat32Array in tongues:
		tongue(Vector2(flame[0], y), flame[1], flame[2], flame[3], flame[4], colors[FxPalette.EDGE], ink)
	const LAYERS: PackedFloat32Array = [1.0, 0.76, 0.52, 0.28]
	for layer: int in LAYERS.size():
		var share := LAYERS[layer]
		for flame: PackedFloat32Array in tongues:
			tongue(Vector2(flame[0] + (share - 1.0) * flame[2] * 0.1, y), flame[1] * share * (0.9 if layer == 3 else 1.0), flame[2] * share, flame[3], flame[4], colors[layer + 1])


## Glowing specks rising from `from` over `span` (width, height).
func embers(from: Vector2, count: int, span: Vector2, time: float, colors: PackedColorArray, size: float = 1.5) -> void:
	for index: int in count:
		var turn := time * (0.45 + 0.5 * rnd(index + 3)) + rnd(index + 40)
		var s := fposmod(turn, 1.0)
		var x := from.x + (rnd(index * 7 + floorf(turn)) - 0.5) * span.x + sin(s * 8.0 + index) * 5.0
		var radius := size * (0.5 + rnd(index)) * pow(1.0 - s, 0.7) * minf(1.0, s * 8.0)
		dot(Vector2(x, from.y - s * span.y), radius, colors[2 + index % 3])


## A lightning bolt along `points`, thinner to its end.
func bolt(points: PackedVector2Array, width: float, colors: PackedColorArray, strength: float = 1.0) -> void:
	for layer: Array in [[2.6, Color(colors[FxPalette.DARK], 0.75 * strength)], [1.6, Color(colors[FxPalette.MAIN], strength)], [0.8, Color(1.0, 1.0, 1.0, strength)]]:
		var widths := PackedFloat32Array()
		for index: int in points.size():
			widths.append(width * float(layer[0]) * (1.0 - 0.75 * index / (points.size() - 1.0)) / 2.0)
		var left := ShapeCanvas.offset(points, widths)
		for index: int in widths.size():
			widths[index] *= -1.0
		strip(left, ShapeCanvas.offset(points, widths), layer[1])


## The moon of a cut: along the circle of `radius` from angle `from` to
## `to`, shown between the parts `tail` and `head` of the way.
func crescent(radius: float, from: float, to: float, thick: float, tail: float, head: float, color: Color) -> void:
	const STEPS: int = 22
	if head - tail < 0.01 or thick <= 0.05:
		return
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for step: int in STEPS + 1:
		var s := float(step) / STEPS
		var way := Vector2.from_angle(lerpf(from, to, lerpf(tail, head, s)))
		outer.append(way * radius)
		inner.append(way * (radius - thick * pow(maxf(sin(PI * pow(s, 1.5)), 0.0), 0.9)))
	strip(outer, inner, color)


## A tumbling stone.
func stone(center: Vector2, radius: float, turn: float, seed: float, colors: PackedColorArray) -> void:
	if radius <= 0.2:
		return
	var outline := PackedVector2Array()
	for index: int in 6:
		outline.append(center + Vector2.from_angle(turn + TAU * index / 6.0) * radius * (0.7 + 0.45 * rnd(seed + index)))
	inked(outline, colors[FxPalette.DARK], minf(2.0, radius * 0.6), colors[FxPalette.EDGE])
	fill(PackedVector2Array([outline[3], outline[4], outline[5], center]), colors[FxPalette.MAIN])


## A leaf or petal from curves of an SVG path, once per path.
func path(outline: String, color: Color, ink_width: float = 0.0, ink: Color = INK) -> void:
	var points := SideOutline.read_shape(outline)
	if ink_width > 0.0:
		canvas.stroke_behind(points, _faded(ink), ink_width)
	canvas.fill(points, _faded(color))


func _faded(color: Color) -> Color:
	return Color(color, color.a * alpha)


# So many that the sides stray no more than STRAY from the round.
func _sides(radius: float) -> int:
	var seen := radius * canvas.transform.x.length() * _pixels
	return clampi(ceili(PI * sqrt(seen / (2.0 * STRAY))), 6, 96) / 2 * 2


static func _circle(sides: int) -> PackedVector2Array:
	if not _circles.has(sides):
		var points := PackedVector2Array()
		for side: int in sides:
			points.append(Vector2.from_angle(TAU * side / sides))
		_circles[sides] = points
	return _circles[sides]


## A way from `from` to `to` that forks aside like lightning.
static func jagged(from: Vector2, to: Vector2, seed: float, stray: float, halvings: int = 5) -> PackedVector2Array:
	var points := PackedVector2Array([from, to])
	for halving: int in halvings:
		var next := PackedVector2Array([points[0]])
		var reach := stray / pow(2.0, halving)
		for index: int in range(1, points.size()):
			var aside := Vector2(rnd(seed + halving * 31 + index * 7) - 0.5, (rnd(seed + halving * 17 + index * 3) - 0.5) * 0.35) * reach * 2.0
			next.append((points[index - 1] + points[index]) / 2.0 + aside)
			next.append(points[index])
		points = next
	return points


# --- Numbers ---

## A number from 0 to 1 that always belongs to `n`, and to the seed of `begin`.
static func rnd(n: float) -> float:
	return fposmod(sin((n + _seed) * 127.1 + 11.7) * 43758.5453, 1.0)


## How far `time` is on the way between two moments, 0..1.
static func part(time: float, from: float, to: float) -> float:
	return clampf((time - from) / (to - from), 0.0, 1.0)


## Fast at first.
static func out(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)


## Slow at first.
static func ease_in(t: float) -> float:
	return pow(clampf(t, 0.0, 1.0), 2.0)


## Goes a little too far before it settles at 1.
static func spring(t: float) -> float:
	var left := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + 2.7 * left * left * left + 1.7 * left * left


## Up and down again over 0..1.
static func swell(t: float) -> float:
	return maxf(sin(PI * clampf(t, 0.0, 1.0)), 0.0)
