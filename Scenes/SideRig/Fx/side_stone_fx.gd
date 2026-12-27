class_name SideStoneFx
extends RefCounted
## Stone out of the ground under a fighter's great blow: pebbles that rise
## while he gathers strength, slabs along the strike, burning cracks.
## [codeblock]
## SideStoneFx.paint_pillar(canvas, SideFx.new(&"pillar", Vector2(24.0, 0.0)), false)
## [/codeblock]


## A blow lands: cracks in the air, a push of wind through the target and
## rubble thrown back.
static func paint_blow(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const GREAT: float = 16.0 ## The last blow brings its own rocks.
	if not is_front:
		return
	var zoom := 0.62 + fx.size * 0.05
	if fx.age < 11.0:
		_paint_push(canvas, fx, zoom)
	if fx.age < 13.0 and fx.size < GREAT:
		for index: int in 6:
			var angle := fx.angle + PI + (index - 2.5) * 0.62 + SideFx.scatter(fx.seed_number + index) * 0.3
			var way := Vector2.from_angle(angle) * (13.0 + 11.0 * SideFx.scatter(fx.seed_number + index * 2)) * zoom
			SideStone.paint_crack(canvas, SideStone.make_crack(Vector2.ZERO, way, 4, fx.seed_number + index * 5, 1.8), (fx.age + 1.5) / 3.0, 0.85 * zoom * (1.0 - pow(fx.age / 13.0, 2.0)))
	if fx.age < 3.0:
		var flash := PackedVector2Array()
		for index: int in 6:
			flash.append(Vector2.from_angle(fx.angle + index * PI / 3.0) * (9.0 - fx.age * 2.0) * zoom)
		canvas.fill(flash, SideStone.CORE)
	if fx.age > 1.0 and fx.size < GREAT:
		_paint_rubble(canvas, fx)


static func _paint_push(canvas: ShapeCanvas, fx: SideFx, zoom: float) -> void:
	const STEPS: int = 12
	for index: int in 3:
		var part := (fx.age - index * 1.6) / 8.0
		if part <= 0.0 or part >= 1.0:
			continue
		var radius := (15.0 + index * 3.0) * zoom
		var center := Vector2((6.0 + 40.0 * SideKeys.ease_value("q", part)) * zoom - radius, 0.0)
		var spread := 0.95 - part * 0.3
		var arc := PackedVector2Array()
		for step: int in STEPS + 1:
			arc.append((center + Vector2.from_angle(lerpf(-spread, spread, float(step) / STEPS)) * (radius + 6.0)).rotated(fx.angle))
		var width := 5.4 * zoom * pow(1.0 - part, 0.7)
		canvas.stroke(arc, false, SideStone.GLOW, width)
		canvas.stroke(arc, false, SideStone.CORE, width * 0.42)


static func _paint_rubble(canvas: ShapeCanvas, fx: SideFx) -> void:
	var way := Vector2.from_angle(fx.angle)
	for index: int in roundi(3.0 + fx.size * 0.45):
		var number := fx.seed_number + index * 3.7
		var shard := SideStone.Shard.new()
		shard.from = Vector2(-way.x * 6.0 + (SideFx.scatter(number + 6.0) - 0.5) * 14.0, (SideFx.scatter(number + 7.0) - 0.5) * 18.0)
		shard.speed = Vector2(-way.x * (0.5 + 2.0 * SideFx.scatter(number)) + (SideFx.scatter(number + 1.0) - 0.5) * 1.6, -way.y - 1.2 - 2.6 * SideFx.scatter(number + 4.0))
		shard.size = 0.55 + fx.size * 0.03
		SideStone.paint_shard(canvas, shard, fx.age, -fx.at.y, number)


## Pebbles lift off and tremble for `size` frames, then drop, or are blown
## `towards`.
static func paint_gravity(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if is_front:
		return
	var open := clampf(fx.age / 24.0, 0.0, 1.0)
	var over := fx.age - fx.size
	for index: int in 4:
		var side := index - 1.5
		var crack := SideStone.make_crack(Vector2(side * 9.0, 2.0), Vector2(side * 24.0, 3.0 + (index % 2) * 7.0), 6, index * 7 + 3, 1.6)
		SideStone.paint_crack(canvas, crack, open, 0.9 * clampf(1.0 - over / 14.0, 0.0, 1.0))
	var fallen := maxf(0.0, over)
	for index: int in 13:
		var number := index * 5.3 + 1.0
		var rise := clampf((fx.age - SideFx.scatter(number) * 9.0) / 20.0, 0.0, 1.0)
		var radius := (1.6 + 3.0 * SideFx.scatter(number + 3.0)) * minf(1.0, rise * 4.0)
		var height := (12.0 + 62.0 * SideFx.scatter(number + 1.0)) * SideKeys.ease_value("q", rise)
		var blown := fx.towards * fallen * (4.0 + 5.0 * SideFx.scatter(number + 4.0))
		var y := -height + sin(fx.age * 0.5 + number) * 1.2 + (0.3 if fx.towards == 0.0 else 0.05) * fallen * fallen
		var x := (SideFx.scatter(number + 2.0) - 0.5) * 118.0 + sin(fx.age * 1.9 + number) * 0.5 * open + blown
		SideStone.paint_rock(canvas, Vector2(x, minf(-radius * 0.5, y)), radius * clampf(1.5 - fallen / 14.0, 0.0, 1.0), number, number + fx.age * 0.03 + blown * 0.05)


## A row of slabs that runs along the blow.
static func paint_spikes(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if is_front:
		return
	var side := -1.0 if fx.towards < 0.0 else 1.0
	for index: int in 4:
		var height := (13.0 + index * 6.0 * fx.size) * (0.85 + 0.3 * SideFx.scatter(fx.seed_number + index))
		SideStone.paint_slab(canvas, side * index * 18.0, Vector2(13.0 + index * fx.size, height), side * 0.32, fx.age - index * 1.6, fx.seed_number + index, 20.0 + index * 2.0)


## One slab as high as a man, under an uppercut.
static func paint_pillar(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if is_front:
		return
	var side := -1.0 if fx.towards < 0.0 else 1.0
	SideStone.paint_slab(canvas, -side * 15.0, Vector2(13.0, 24.0), -side * 0.2, fx.age - 2.0, 5.0)
	SideStone.paint_slab(canvas, side * 15.0, Vector2(12.0, 20.0), side * 0.24, fx.age - 3.0, 8.0)
	SideStone.paint_slab(canvas, 0.0, Vector2(21.0, 62.0), side * 0.1, fx.age, 2.0, 24.0)


## A blow into the ground: it splits, and slabs stand up on both sides.
static func paint_fissure(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const HEIGHTS: Array[float] = [34.0, 23.0, 13.0]
	if not is_front:
		for side: float in [-1.0, 1.0]:
			for index: int in [2, 1, 0]:
				SideStone.paint_slab(canvas, side * (17.0 + index * 17.0), Vector2(15.0 - index * 2.0, HEIGHTS[index] * fx.size), side * 0.42, fx.age - index * 2.0, index * 4.0 + side + 20.0, 24.0)
		return
	for index: int in 5:
		var side := index - 2.0
		var crack := SideStone.make_crack(Vector2(0.0, 4.0), Vector2(side * 32.0, 6.0 + (2.0 - absf(side)) * 9.0), 7, index * 11 + 4, 2.4)
		SideStone.paint_crack(canvas, crack, (fx.age + 1.0) / 5.0, 1.2 * clampf(1.0 - (fx.age - 18.0) / 16.0, 0.0, 1.0))
	for index: int in 9:
		var number := 70.0 + index * 3.7
		var shard := SideStone.Shard.new()
		shard.from = Vector2(0.0, -2.0)
		shard.speed = Vector2((SideFx.scatter(number) - 0.5) * 6.0, -3.0 - 3.6 * SideFx.scatter(number + 1.0))
		SideStone.paint_shard(canvas, shard, fx.age, 4.0, number)


## Sand whirled round the hips by a turning blow, behind and before him.
static func paint_sand(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const FLAT: float = 0.3
	const STEPS: int = 12
	## Height, width of the band, radius less, colour.
	var bands: Array[Array] = [[0.0, 13.0, 0.0, SideStone.SAND], [0.0, 5.0, 0.0, SideStone.CORE], [-44.0, 7.0, 9.0, SideStone.SAND], [48.0, 6.0, 9.0, SideStone.SAND]]
	var part := fx.age / 17.0
	var radius := 26.0 + 26.0 * SideKeys.ease_value("q", part)
	for index: int in bands.size():
		var band := bands[index]
		var start := fx.age * 0.42 + index * 0.9
		var half: float = band[1] * (1.0 - part) / 2.0
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for step: int in STEPS * 2 + 1:
			var angle := start + 3.85 * step / (STEPS * 2)
			if (sin(angle) > 0.0) == is_front:
				outer.append((Vector2.from_angle(angle) * (radius - band[2] + half) + Vector2(0.0, band[0])) * Vector2(1.0, FLAT))
				inner.append((Vector2.from_angle(angle) * (radius - band[2] - half) + Vector2(0.0, band[0])) * Vector2(1.0, FLAT))
			elif outer.size() > 1 or step == STEPS * 2:
				_fill_band(canvas, outer, inner, band[3])
			else:
				outer.clear()
				inner.clear()
		_fill_band(canvas, outer, inner, band[3])


static func _fill_band(canvas: ShapeCanvas, outer: PackedVector2Array, inner: PackedVector2Array, color: Color) -> void:
	if outer.size() > 1:
		canvas.fill_strip(outer, inner, color)
	outer.clear()
	inner.clear()


## Stones drawn in to the fist while pebbles float, `share` of the way
## through; they close round it like a shell.
static func paint_gather(canvas: ShapeCanvas, hand: Vector2, age: float, frames: float) -> void:
	for index: int in 18:
		var part := (age - index / 18.0 * frames * 0.8) / 12.0
		if part <= 0.0 or part >= 1.0:
			continue
		var angle := SideFx.scatter(index * 3.7) * TAU + part * 1.9
		var away := 6.0 + 44.0 * (1.0 - part * part)
		var at := hand + Vector2(cos(angle), sin(angle) * 0.8) * away
		SideStone.paint_rock(canvas, Vector2(at.x, minf(-2.0, at.y)), (1.3 + 1.5 * SideFx.scatter(index + 9.0) * (1.0 - part * 0.4)) * clampf(part * 4.0, 0.0, 1.0), index * 5.1, angle * 2.0)
	var shell := clampf((age / frames - 0.3) / 0.6, 0.0, 1.0)
	for index: int in 8:
		var part := clampf(shell * 8.0 - index, 0.0, 1.0)
		var angle := index * 2.4 + 0.5
		var stone := 4.4 if index == 0 else 3.1
		SideStone.paint_rock(canvas, hand + Vector2.from_angle(angle) * (0.0 if index == 0 else 4.3), stone * SideKeys.ease_value("q", part), index * 7 + 2, angle)
