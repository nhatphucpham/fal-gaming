class_name StageAerial
extends Node2D
## The place seen from above: the road along the stage's line, and fields,
## trees and roofs in rows before and behind it. Things are drawn for the
## pitch of the lens, their feet in stage units. One stretch is painted once
## and laid out side by side, so it goes on for as long as the camera does.

## Half as wide as a stretch.
const HALF: float = 230.0
const WALL_ROW: float = -132.0
const TILES: int = 3
## The bare ground reaches this far, to the frame's edges and past them.
const WIDE: float = 1600.0
const TALL: float = 900.0
## Rows of things, in units of depth from the stage's line, the farthest
## first.
const BACK_ROWS: Array[float] = [-466.0, -390.0, -318.0, -252.0, -190.0, -132.0, -78.0]
const TALLEST: float = 92.0
const FRONT_ROWS: Array[float] = [118.0, 176.0, 238.0, 304.0]

var _place_id: StringName = &"place.mountain"
var _light: StageLight
var _angle_id: StringName = &""
var _upright: float = 1.0
var _lying: float = 0.5
var _ground := Node2D.new()
var _tiles: Array[Node2D] = []
## The stretch, the same on every tile; null until one is seen.
var _stretch: ArrayMesh


func _init() -> void:
	_ground.draw.connect(_paint_ground)
	add_child(_ground)
	for index: int in TILES:
		var tile := Node2D.new()
		tile.draw.connect(_paint_tile.bind(tile))
		add_child(tile)
		_tiles.append(tile)


func show_place(place_id: StringName, light: StageLight) -> void:
	_place_id = place_id
	_light = light
	_repaint()


## Shows what is around `center_x` as `lens` sees it.
func follow(lens: StageLens, center_x: float) -> void:
	if lens.angle_id != _angle_id:
		_angle_id = lens.angle_id
		_lying = lens.lying
		# True to the pitch: nothing here was drawn for a side view.
		_upright = sqrt(1.0 - _lying * _lying)
		_repaint()
	_ground.position.x = center_x
	var first := roundi(center_x / (HALF * 2.0)) - TILES / 2
	for index: int in TILES:
		_tiles[posmod(first + index, TILES)].position.x = (first + index) * HALF * 2.0


func _repaint() -> void:
	_stretch = null
	_ground.queue_redraw()
	for tile: Node2D in _tiles:
		tile.queue_redraw()


func _paint_ground() -> void:
	var b := StageBrush.new(_light)
	var ground := StageGrounds.new(_place_id, _light)
	b.quad(-WIDE, -TALL, WIDE * 2.0, TALL * 2.0, ground.soil)
	if ground.has_water:
		b.quad(-WIDE, -TALL, WIDE * 2.0, TALL + _deep(-58.0), ground.water)
		b.quad(-WIDE, _deep(-60.0), WIDE * 2.0, 2.4, ground.soil.lightened(0.18))
	var half := ground.half * _lying
	b.quad(-WIDE, -half, WIDE * 2.0, half * 2.0, ground.road)
	for side: float in [-1.0, 1.0]:
		b.quad(-WIDE, side * half - 0.7, WIDE * 2.0, 1.4, ground.trim)
	if not ground.is_paved and not ground.is_indoors:
		for wheel: float in [-0.36, 0.36]:
			b.quad(-WIDE, wheel * half - 0.7, WIDE * 2.0, 1.4, Color(ground.road.darkened(0.14), 0.7))
	b.finish(_ground)


func _paint_tile(tile: Node2D) -> void:
	if _stretch == null:
		_stretch = _paint_stretch()
	StageBrush.show_mesh(tile, _stretch)


func _paint_stretch() -> ArrayMesh:
	var b := StageBrush.new(_light)
	var ground := StageGrounds.new(_place_id, _light)
	if ground.is_paved:
		_pave(b, ground)
	elif ground.is_indoors:
		_lay_tiles(b, ground)
	else:
		_strew(b, ground)
	for row: float in BACK_ROWS:
		_paint_row(b, ground, row)
	# So far before the characters that nothing in front reaches up to them.
	var clear := (TALLEST * _upright + 14.0) / _lying
	for row: float in FRONT_ROWS:
		_paint_row(b, ground, row + maxf(0.0, clear - FRONT_ROWS[0]))
	return b.make_mesh()


func _pave(b: StageBrush, ground: StageGrounds) -> void:
	var half := ground.half * _lying
	for row: int in 4:
		var y := -half + (row + 0.5) * half / 2.0
		if row > 0:
			b.quad(-HALF, y - half / 4.0 - 0.3, HALF * 2.0, 0.6, ground.road.darkened(0.2))
		for slab: int in 16:
			var x := -HALF + (slab + 0.5 * (row % 2)) * HALF / 8.0
			b.quad(x, y - half / 4.0, 0.6, half / 2.0, ground.road.darkened(0.2))


func _lay_tiles(b: StageBrush, ground: StageGrounds) -> void:
	for line: int in 12:
		b.quad(-HALF + line * HALF / 6.0, -TALL, 0.6, TALL + _deep(-ground.half) - 1.0, ground.soil.darkened(0.16))
		b.quad(-HALF + line * HALF / 6.0, _deep(ground.half) + 1.0, 0.6, TALL, ground.soil.darkened(0.16))
	for line: int in 14:
		var z := (line - 7) * 60.0 + 30.0
		if absf(z) > ground.half:
			b.quad(-HALF, _deep(z), HALF * 2.0, 0.6, ground.soil.darkened(0.16))


func _strew(b: StageBrush, ground: StageGrounds) -> void:
	var green := _light.near.lerp(_light.ground, 0.4)
	for index: int in 150:
		var at := Vector2(b.dice.randf_range(-HALF, HALF) * 0.98, _deep(b.dice.randf_range(-480, 330)))
		if ground.has_water and at.y < _deep(-62.0):
			b.quad(at.x, at.y, b.dice.randf_range(8, 24), 0.7, Color(_light.sky_low.lightened(0.3), 0.5))
		elif absf(at.y) < ground.half * _lying:
			b.oval(at, Vector2(1.5, 1.0), ground.road.darkened(0.14))
		else:
			b.blot(at, Vector2(b.dice.randf_range(2, 5), b.dice.randf_range(1.2, 2.6)), Color(green, 0.5))


# Things of one row, a different one at each place across the stretch.
func _paint_row(b: StageBrush, ground: StageGrounds, row: float) -> void:
	const PLACES: int = 6
	var is_behind := row < 0.0
	var index := absi(roundi(row))
	for place: int in PLACES:
		var x := -HALF + (place + 0.5) * HALF * 2.0 / PLACES
		var at := Vector2(x + b.dice.randf_range(-16, 16), _deep(row + b.dice.randf_range(-12, 12)))
		var turn := posmod(place * 5 + index, 4)
		if ground.has_water and is_behind:
			if row > -80.0 and turn < 2:
				_reeds(b, Vector2(at.x, _deep(-58.0)))
			continue
		match _place_id:
			&"place.camp":
				if turn < 2:
					_tent(b, at)
				elif turn == 2:
					_tree(b, at, b.dice.randf_range(24, 40))
			&"place.village":
				if turn < 2:
					_house(b, at, Color("7d5a3c"))
				elif turn == 2:
					_field(b, at)
				else:
					_tree(b, at, b.dice.randf_range(26, 44))
			&"place.road":
				if turn < 2:
					_field(b, at)
				else:
					_tree(b, at, b.dice.randf_range(28, 50))
			&"place.palace":
				if place % 2 == 0:
					_column(b, Vector2(x, _deep(row)), 74.0, _light.lit(Color("a8382a")))
			&"place.temple":
				if place % 2 == 1:
					_column(b, Vector2(x, _deep(row)), 78.0, _light.lit(Color("a23a2a")))
			&"place.tent":
				# Inside there is nothing but the cloth, far from the camera.
				pass
			&"place.ruins":
				if turn < 3:
					_column(b, at, b.dice.randf_range(12, 46), _light.lit(StageProps.STONE))
				else:
					_tree(b, at, b.dice.randf_range(20, 34))
			&"place.gate":
				if row == WALL_ROW:
					if place == 0:
						_wall(b, _deep(row))
				elif turn < 2 and is_behind:
					_house(b, at, Color("3f4a58"))
				elif turn != 3:
					_tree(b, at, b.dice.randf_range(24, 40))
			&"place.bamboo":
				for stem: int in 2:
					_bamboo(b, at + Vector2(stem * 30.0 - 15.0, b.dice.randf_range(-7, 7)))
			&"place.forest":
				_great_tree(b, at + Vector2(b.dice.randf_range(-12, 12), 0), b.dice.randf_range(52, 84))
			_:
				_tree(b, at + Vector2(b.dice.randf_range(-14, 14), 0), b.dice.randf_range(28, 62))


# --- Things, `at` their feet ---

func _tree(b: StageBrush, at: Vector2, tall: float) -> void:
	var color := _light.near
	var wide := tall * 0.34
	_shade(b, at, wide * 1.1)
	b.line(at, at - Vector2(0, tall * 0.4 * _upright), _light.lit(Palette.WOOD).darkened(0.3), tall * 0.06)
	for tier: int in 5:
		var up := lerpf(0.28, 1.0, tier / 4.0) * tall * _upright
		var half := wide * (1.0 - tier * 0.21)
		b.oval(at - Vector2(0, up), Vector2(half, half * lerpf(0.55, 1.0, _lying)), color.darkened(0.12).lerp(color.lightened(0.16), tier / 4.0))


# Wide crowns that all but close over the ground.
func _great_tree(b: StageBrush, at: Vector2, tall: float) -> void:
	const HEAPS: int = 5
	var wide := tall * 0.46
	var top := at - Vector2(0, tall * 0.8 * _upright)
	_shade(b, at, wide * 0.85)
	b.line(at, top, _light.lit(Palette.WOOD).darkened(0.3), tall * 0.1)
	for heap: int in HEAPS:
		var way := Vector2.from_angle(PI * 1.5 + TAU * heap / HEAPS)
		StageWoods.paint_crown(b, top + way * Vector2(wide, wide * _lying) * 0.5, wide * 0.55, 0.06 * way.y)
	StageWoods.paint_crown(b, top - Vector2(0, tall * 0.1 * _upright), wide * 0.62, -0.05)


func _bamboo(b: StageBrush, at: Vector2) -> void:
	var color := _light.lit(Color("5d8a4c"))
	var tall := b.dice.randf_range(64, 92)
	_shade(b, at, 13.0)
	for stem: int in 4:
		var foot := at + Vector2(b.dice.randf_range(-6, 6), b.dice.randf_range(-3, 3))
		var top := foot + Vector2(b.dice.randf_range(-10, 10), -tall * _upright)
		b.line(foot, top, color.darkened(0.1), 1.8)
		for leaf: int in 9:
			var tip := top + Vector2.from_angle(TAU * leaf / 9.0 + b.dice.randf()) * Vector2(15.0, 15.0 * lerpf(0.6, 1.0, _lying))
			var side := (tip - top).orthogonal().normalized() * 2.0
			b.poly(PackedVector2Array([top, top.lerp(tip, 0.45) + side, tip, top.lerp(tip, 0.45) - side]), color.lightened(0.03 * (leaf % 4)))


func _house(b: StageBrush, at: Vector2, roof: Color) -> void:
	const HALF_WIDE: float = 27.0
	const HALF_DEEP: float = 19.0
	const EAVES: float = 27.0
	const RIDGE: float = 45.0
	var color := _light.lit(roof)
	var front := at.y + HALF_DEEP * _lying
	var eaves_front := front + 4.0 * _lying - EAVES * _upright
	var eaves_back := at.y - (HALF_DEEP + 4.0) * _lying - EAVES * _upright
	var ridge := at.y - RIDGE * _upright
	b.poly(PackedVector2Array([Vector2(at.x - HALF_WIDE, front), Vector2(at.x + HALF_WIDE + 16, front + 4), Vector2(at.x + HALF_WIDE + 16, eaves_back + 14), Vector2(at.x + HALF_WIDE, eaves_back + 8)]), Color(0, 0, 0.05, 0.16))
	b.quad(at.x - HALF_WIDE, eaves_front - 1.0, HALF_WIDE * 2.0, front - eaves_front + 1.0, _light.lit(Color("c9ae84")))
	b.quad(at.x - 6, front - 21.0 * _upright, 12, 21.0 * _upright, _light.near.darkened(0.3))
	if _light.stars > 0.2:
		b.quad(at.x + 11, front - 20.0 * _upright, 8, 8.0 * _upright, Color("ffcf7a"))
	var wide := HALF_WIDE + 6.0
	b.poly(PackedVector2Array([Vector2(at.x - wide, eaves_back), Vector2(at.x + wide, eaves_back), Vector2(at.x + wide * 0.8, ridge), Vector2(at.x - wide * 0.8, ridge)]), color.darkened(0.16))
	b.poly(PackedVector2Array([Vector2(at.x - wide * 0.8, ridge), Vector2(at.x + wide * 0.8, ridge), Vector2(at.x + wide, eaves_front), Vector2(at.x - wide, eaves_front)]), color)
	for rib: int in 9:
		var part := (rib + 1) / 10.0 * 2.0 - 1.0
		b.line(Vector2(at.x + part * wide * 0.8, ridge), Vector2(at.x + part * wide, eaves_front), color.darkened(0.14), 0.7)
	b.quad(at.x - wide * 0.8, ridge - 1.2, wide * 1.6, 2.6, color.lightened(0.16))


func _tent(b: StageBrush, at: Vector2) -> void:
	const HALF_SIDE: float = 24.0
	var canvas := _light.lit(Palette.PAPER_DARK)
	var top := at - Vector2(0, 40.0 * _upright)
	var deep := HALF_SIDE * _lying
	_shade(b, at + Vector2(6, 4), HALF_SIDE * 1.1)
	var corners := [at + Vector2(-HALF_SIDE, deep), at + Vector2(HALF_SIDE, deep), at + Vector2(HALF_SIDE, -deep), at + Vector2(-HALF_SIDE, -deep)]
	b.poly(PackedVector2Array([corners[3], corners[2], top]), canvas.lightened(0.05))
	b.poly(PackedVector2Array([corners[0], corners[3], top]), canvas.darkened(0.05))
	b.poly(PackedVector2Array([corners[1], corners[2], top]), canvas.darkened(0.2))
	b.poly(PackedVector2Array([corners[0], corners[1], top]), canvas)
	b.poly(PackedVector2Array([at + Vector2(-6, deep), at + Vector2(6, deep), at.lerp(top, 0.62) + Vector2(0, deep * 0.38)]), _light.near.darkened(0.4))
	b.disc(top, 2.4, _light.lit(Palette.VERMILION))


func _column(b: StageBrush, at: Vector2, tall: float, color: Color) -> void:
	const HALF_WIDE: float = 8.0
	var round := Vector2(HALF_WIDE, HALF_WIDE * _lying)
	_shade(b, at, HALF_WIDE * 1.7)
	b.oval(at, round * 1.35, _light.lit(Color("bfa77c")))
	b.quad(at.x - HALF_WIDE, at.y - tall * _upright, HALF_WIDE * 2.0, tall * _upright, color)
	b.quad(at.x + HALF_WIDE * 0.3, at.y - tall * _upright, HALF_WIDE * 0.7, tall * _upright, color.darkened(0.18))
	b.oval(at, Vector2(HALF_WIDE, round.y), color)
	b.oval(at - Vector2(0, tall * _upright), round, color.lightened(0.14))


# Across the whole stretch, with a gate in its middle.
func _wall(b: StageBrush, y: float) -> void:
	const HIGH: float = 46.0
	const THICK: float = 22.0
	var stone := _light.lit(Color("8d8a84"))
	var top := y - HIGH * _upright
	b.quad(-HALF, top, HALF * 2.0, HIGH * _upright, stone)
	b.quad(-HALF, top - THICK * _lying, HALF * 2.0, THICK * _lying, stone.lightened(0.12))
	for index: int in 30:
		b.quad(-HALF + index * HALF / 15.0, top - 5.0, 8.0, 6.0, stone.lightened(0.04))
	b.quad(-20, y - 36.0 * _upright, 40, 36.0 * _upright, _light.lit(Color("6b3b26")))
	b.line(Vector2(0, y - 36.0 * _upright), Vector2(0, y), Palette.INK, 1.0)
	_house(b, Vector2(0, top - 4.0), Color("3f4a58"))


func _field(b: StageBrush, at: Vector2) -> void:
	var wide := b.dice.randf_range(24, 31)
	var deep := 19.0 * _lying
	var color := _light.ground.lerp(_light.lit([Color("86a04e"), Color("a3a552"), Color("6f9455")][b.dice.randi() % 3]), 0.7)
	b.quad(at.x - wide - 1.4, at.y - deep - 1.4, wide * 2.0 + 2.8, deep * 2.0 + 2.8, _light.ground.darkened(0.16))
	b.quad(at.x - wide, at.y - deep, wide * 2.0, deep * 2.0, color)
	for furrow: int in 5:
		b.quad(at.x - wide + 2.0, at.y - deep + (furrow + 0.7) * deep * 0.38, wide * 2.0 - 4.0, 0.8, color.darkened(0.12))


func _reeds(b: StageBrush, at: Vector2) -> void:
	for index: int in 8:
		var foot := at + Vector2(b.dice.randf_range(-12, 12), b.dice.randf_range(-3, 3))
		b.line(foot, foot + Vector2(b.dice.randf_range(-4, 4), -26.0 * _upright), _light.near, 1.0)


func _shade(b: StageBrush, at: Vector2, half: float) -> void:
	b.blot(at + Vector2(half * 0.3, half * 0.12), Vector2(half, half * _lying), Color(0, 0, 0.05, 0.17))


func _deep(z: float) -> float:
	return z * _lying
