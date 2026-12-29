class_name SideSwordFx
extends RefCounted
## What a swordsman's great blow stirs up: ink that gathers on the blade held
## high, wind that closes round him, the pieces his cut flings off and the
## ground giving way under it.
## [codeblock]
## SideSwordFx.paint_quake(canvas, SideFx.new(&"quake", Vector2.ZERO), true)
## [/codeblock]

const _INK := Color("241c30")
const _PAPER := Color("f6efdf")
const _STEEL := Color("a9c8f6")
const _DUST := Color("fbf1dd")


## Streaks of wind circle him, faster and closer, and leaves of ink are drawn
## in. Lasts `fx.size` frames.
static func paint_gale(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const STREAKS: int = 7
	const LEAVES: int = 10
	var part := fx.age / fx.size
	if part >= 1.0:
		return
	var shown := minf(1.0, part * 4.0) * minf(1.0, (1.0 - part) * 5.0)
	for index: int in STREAKS:
		var high := 3.0 + 11.0 * index
		var radius := lerpf(58.0, 27.0, part) * (0.8 + 0.35 * SideFx.scatter(index + 2))
		var from := SideFx.scatter(index) * TAU + part * (7.0 + 5.0 * part)
		var line := PackedVector2Array()
		for step: int in 13:
			var angle := fposmod(from + step * 0.115, TAU)
			if (sin(angle) > 0.0) == is_front:
				line.append(Vector2(cos(angle) * radius, -high + sin(angle) * radius * 0.2))
			elif line.size() > 2:
				break
			else:
				line.clear()
		if line.size() > 2:
			canvas.stroke(line, false, Color(_INK if index % 3 == 0 else _PAPER, 0.8 * shown), 1.5 if index % 3 == 0 else 1.1)
	for index: int in LEAVES:
		var angle := SideFx.scatter(index + 40) * TAU + part * 6.0
		if (sin(angle) > 0.0) != is_front:
			continue
		var radius := lerpf(80.0, 14.0, part * part) * (0.6 + 0.5 * SideFx.scatter(index + 50))
		var at := Vector2(cos(angle) * radius, -8.0 - 62.0 * SideFx.scatter(index + 60) + sin(angle) * radius * 0.2)
		_paint_leaf(canvas, at, angle * 2.0, 2.6, Color(_INK, 0.85 * shown))


## What gathers on a blade: tongues of ink with light at their root, licking
## up from it wherever it points. `fx.path` is its middle and its tip.
static func paint_aura(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const TONGUES: int = 12
	const LEAVES: int = 9
	const GROW_FRAMES: float = 12.0
	if fx.path.size() < 2 or fx.age >= fx.size:
		return
	var grown := SideKeys.ease_value("o", minf(1.0, fx.age / GROW_FRAMES)) * minf(1.0, (fx.size - fx.age) / 5.0)
	var root := fx.path[0]
	var along := fx.path[1] - root
	var ahead := along.normalized()
	var aside := ahead.orthogonal()
	if is_front:
		canvas.stroke(PackedVector2Array([root, fx.path[1]]), false, Color(_PAPER, 0.75 * grown), 1.6)
		return
	for index: int in TONGUES:
		var part := fposmod(fx.age / 20.0 + SideFx.scatter(index + 7), 1.0)
		var place := (index + 0.5) / TONGUES
		var from := root + along * place
		var side := 1.0 if index % 2 == 0 else -1.0
		var tall := lerpf(13.0, 24.0, place) * (0.75 + 0.5 * SideFx.scatter(index)) * grown * sin(PI * (0.2 + 0.75 * part))
		var lean := (aside * side * 0.4 + Vector2(0.0, -0.75) + ahead * 0.5) * tall
		var sway := lean.orthogonal() * 0.3 * sin(fx.age * 0.5 + index * 2.1)
		var thick := ahead * 3.6 * grown
		_paint_tongue(canvas, from, lean, sway, thick, Color(_INK, 0.88))
		_paint_tongue(canvas, from, lean * 0.6, sway * 0.6, thick * 0.5, Color(_STEEL, 0.9))
	for index: int in LEAVES:
		var part := fposmod(fx.age / 24.0 + SideFx.scatter(index + 70), 1.0)
		var at := root + along * SideFx.scatter(index + 80) + aside * (SideFx.scatter(index + 90) - 0.5) * 26.0 + Vector2(0.0, -30.0 * part)
		_paint_leaf(canvas, at, index + 4.0 * part, 2.2 * (1.0 - part) * grown, Color(_INK, 1.0 - part))


static func _paint_tongue(canvas: ShapeCanvas, from: Vector2, lean: Vector2, sway: Vector2, thick: Vector2, color: Color) -> void:
	const STEPS: int = 6
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for step: int in STEPS + 1:
		var part := float(step) / STEPS
		var at := from + lean * part + sway * sin(PI * part)
		var half := thick * (1.0 - part) * (0.7 + 0.9 * part)
		left.append(at - half)
		right.append(at + half)
	canvas.fill_strip(left, right, color)


## Pieces of the great cut fly on along its circle.
static func paint_shards(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const LIFE: float = 34.0
	const SHARDS: int = 18
	if not is_front:
		return
	var flown := SideKeys.ease_value("o", fx.age / LIFE)
	for index: int in SHARDS:
		var angle := lerpf(-PI, 0.55, (index + SideFx.scatter(index)) / SHARDS) + 0.5 * flown
		var at := Vector2.from_angle(angle) * (84.0 + 22.0 * SideFx.scatter(index + 11) + 34.0 * flown)
		_paint_leaf(canvas, at, angle + PI / 2.0, (4.0 + 5.0 * SideFx.scatter(index + 5)) * (1.0 - flown), Color(_INK if index % 3 != 0 else _STEEL, minf(1.0, 2.0 - 2.0 * fx.age / LIFE)))


## The ground gives: a ring runs out over it and slivers leap up.
static func paint_quake(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const LIFE: float = 26.0
	const SLIVERS: int = 14
	const STEPS: int = 26
	var part := fx.age / LIFE
	var out := SideKeys.ease_value("o", part)
	if not is_front:
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for step: int in STEPS + 1:
			var way := Vector2.from_angle(TAU * step / STEPS) * Vector2(1.0, 0.13)
			outer.append(way * (20.0 + 100.0 * out) * fx.size)
			inner.append(way * (20.0 + 100.0 * out - 16.0 * (1.0 - part)) * fx.size)
		canvas.fill_strip(outer, inner, Color(_DUST, 0.85 * (1.0 - part)))
		return
	for index: int in SLIVERS:
		var side := 1.0 if index % 2 == 0 else -1.0
		var away := (12.0 + 78.0 * SideFx.scatter(index + 5) * (0.35 + 0.65 * out)) * side * fx.size
		var up := (14.0 + 30.0 * SideFx.scatter(index + 21)) * 4.0 * part * (1.0 - part) * fx.size
		_paint_leaf(canvas, Vector2(away, -1.0 - up), index + 7.0 * part * side, (1.6 + 2.0 * SideFx.scatter(index)) * (1.0 - 0.6 * part), Color(_INK, minf(1.0, (1.0 - part) * 2.0)))


static func _paint_leaf(canvas: ShapeCanvas, at: Vector2, turn: float, size: float, color: Color) -> void:
	if size < 0.1:
		return
	var way := Vector2.from_angle(turn) * size
	var half := way.orthogonal() * 0.32
	canvas.fill(PackedVector2Array([at - way, at + half, at + way, at - half]), color)
