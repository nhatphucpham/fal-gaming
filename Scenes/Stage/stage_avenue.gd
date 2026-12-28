class_name StageAvenue
extends Node2D
## The place seen along the way a character goes: a road that runs to the
## horizon and what stands at its sides, coming nearer or falling behind as
## they walk. Things stand at stations, painted once each; walking moves and
## enlarges them, and the last one behind is set up again ahead, so the road
## never ends and nothing is redrawn. Its units are the stage's, the feet of
## whom the lens looks at in the middle of y 0.
## [codeblock]
## avenue.show_place(&"place.bamboo", light)
## avenue.follow(lens)
## [/codeblock]

const STATIONS: int = 26
const STEP: float = 42.0
## Stations kept behind the one the character stands at.
const BEHIND: int = 2
## Farther ones than this share of the way come out of the haze.
const CLEAR_SHARE: float = 0.55
## The ground goes on below the frame until things are this much larger.
const NEAR_SIZE: float = 6.0
const DEEP: float = 300.0

var _place_id: StringName = &"place.mountain"
## Null for places without a script of their own.
var _place: StagePlace
var _light: StageLight
var _road := Node2D.new()
var _row := Node2D.new()
var _stations: Array[Node2D] = []
## The first station ahead when the row was last put in order.
var _first: int = -1


func _init() -> void:
	_road.draw.connect(_paint_road)
	add_child(_road)
	add_child(_row)
	for index: int in STATIONS:
		var station := Node2D.new()
		station.draw.connect(_paint_station.bind(station, index))
		_row.add_child(station)
		_stations.append(station)


func show_place(place_id: StringName, light: StageLight) -> void:
	_place_id = place_id
	_place = StagePlaces.find(place_id)
	_light = light
	_road.queue_redraw()
	for station: Node2D in _stations:
		station.queue_redraw()


## Sets the stations where `lens` sees them.
func follow(lens: StageLens) -> void:
	var gone := lens.eye_x * lens.way
	var first := floori(gone / STEP) - BEHIND
	if first != _first:
		_first = first
		# The farthest is painted first.
		for ahead: int in STATIONS:
			_row.move_child(_stations[posmod(first + ahead, STATIONS)], STATIONS - 1 - ahead)
	for ahead: int in STATIONS:
		var station := _stations[posmod(first + ahead, STATIONS)]
		var x := (first + ahead) * STEP * lens.way
		var size := lens.get_size(x)
		station.visible = size > 0.0
		if not station.visible:
			continue
		station.transform = lens.place(x)
		var part := (absf(x - lens.eye_x)) / (STEP * STATIONS)
		station.modulate.a = 1.0 - smoothstep(CLEAR_SHARE, 0.92, part)


func _paint_road() -> void:
	var b := StageBrush.new(_light)
	var ground := StageGrounds.new(_place_id, _light)
	b.quad(-StageBrush.REACH, StageLens.EYE_Y, StageBrush.REACH * 2.0, DEEP - StageLens.EYE_Y, ground.soil)
	if ground.has_water:
		_strip(b, 74.0, 900.0, ground.water)
		_strip(b, 70.0, 75.0, ground.soil.lightened(0.18))
	_strip(b, -ground.half, ground.half, ground.road)
	for side: float in [-1.0, 1.0]:
		_strip(b, side * ground.half - 1.4, side * ground.half + 1.4, ground.trim)
		if not ground.is_paved and not ground.is_indoors:
			_strip(b, side * 11.0 - 1.6, side * 11.0 + 1.6, Color(ground.road.darkened(0.14), 0.7))
	if ground.is_paved:
		for lane: float in [-0.5, 0.0, 0.5]:
			_strip(b, lane * ground.half - 0.4, lane * ground.half + 0.4, ground.road.darkened(0.2))
	# The haze over what is far.
	b.fade(StageLens.EYE_Y, StageLens.EYE_Y + 22.0, Color(ground.haze, 0.54), Color(ground.haze, 0.0))
	b.finish(_road)


# A band of the ground from `left` to `right` of the middle, to the horizon.
func _strip(b: StageBrush, left: float, right: float, color: Color) -> void:
	const FAR_SIZE: float = 0.02
	var points := PackedVector2Array()
	for corner: Vector2 in [Vector2(left, FAR_SIZE), Vector2(right, FAR_SIZE), Vector2(right, NEAR_SIZE), Vector2(left, NEAR_SIZE)]:
		points.append(Vector2(corner.x * corner.y, StageLens.EYE_Y * (1.0 - corner.y)))
	b.poly(points, color)


func _paint_station(station: Node2D, index: int) -> void:
	var b := StageBrush.new(_light)
	b.dice.seed = 100 + index
	var ground := StageGrounds.new(_place_id, _light)
	if ground.is_paved:
		b.quad(-ground.half, -0.5, ground.half * 2.0, 0.9, ground.road.darkened(0.2))
	elif ground.is_indoors:
		for side: float in [-1.0, 1.0]:
			b.quad(side * 120.0 - 86.0, -0.3, 172.0, 0.6, ground.soil.darkened(0.16))
	_strew(b, ground)
	for side: float in [-1.0, 1.0]:
		_paint_side(b, ground, side, index)
	b.finish(station)


# Tufts and stones beside the road, and a few on it.
func _strew(b: StageBrush, ground: StageGrounds) -> void:
	if ground.is_indoors or ground.is_bare or _place_id == &"place.tent":
		return
	var green := _light.near.lerp(_light.ground, 0.4)
	for index: int in 9:
		var side := -1.0 if index % 2 == 0 else 1.0
		var x := side * (ground.half + b.dice.randf_range(3.0, 120.0))
		if ground.has_water and x > 66.0:
			b.quad(x + 14.0, -0.3, b.dice.randf_range(10, 26), 0.6, Color(_light.sky_low.lightened(0.3), 0.55))
			continue
		if index % 3 == 2:
			StageProps.rock(b, x, b.dice.randf_range(1.4, 3.4), ground.soil.darkened(0.2))
			continue
		for blade: int in 4:
			var foot := x + (blade - 1.5) * 1.3
			var tip := Vector2(foot + b.dice.randf_range(-1.6, 1.6), -b.dice.randf_range(3.0, 7.0))
			b.poly(PackedVector2Array([Vector2(foot - 0.6, 0), Vector2(foot + 0.6, 0), tip]), green)
	b.oval(Vector2(b.dice.randf_range(-ground.half, ground.half) * 0.8, 0), Vector2(1.6, 0.6), ground.road.darkened(0.16))


# What stands at one side: large things at every other station or fewer, by
# turns left and right.
func _paint_side(b: StageBrush, ground: StageGrounds, side: float, index: int) -> void:
	var turn := posmod(index + (1 if side > 0.0 else 0), 4)
	var edge := side * (ground.half + 12.0)
	var out := side * (ground.half + b.dice.randf_range(44.0, 60.0))
	var dark := _light.near.darkened(0.06)
	if _place != null:
		_place.paint_roadside(b, ground.half, side, turn)
		return
	match _place_id:
		&"place.camp":
			if turn == 0:
				StageProps.tent(b, out)
			elif turn == 2:
				StageProps.banner(b, edge)
		&"place.village":
			if turn % 2 == 0:
				StageProps.house(b, side * (ground.half + 40.0))
			elif turn == 1:
				StageProps.road_lantern(b, edge)
		&"place.palace":
			if turn % 2 == 0:
				StageProps.palace_column(b, side * 66.0)
			elif turn == 1:
				b.lantern(side * 46.0, -84)
		&"place.temple":
			if turn % 2 == 0:
				StageRooms.paint_pillar(b, side * 58.0)
			elif turn == 1:
				b.lantern(side * 46.0, -88)
		&"place.tent":
			if turn % 2 == 0:
				StageRooms.paint_tent_post(b, side * 88.0)
		&"place.bamboo":
			for stem: int in 3:
				var x := side * (ground.half + 10.0 + stem * 24.0 + b.dice.randf_range(-6, 6))
				StageProps.bamboo(b, x, 0.0, 3.4, _light.lit(Color("5d8a4c")).lerp(_light.near, stem * 0.18))
		&"place.forest":
			StageWoods.paint_roadside(b, side, ground.half, turn)
		&"place.gate":
			if turn == 0:
				StageProps.banner(b, edge)
			elif turn == 2:
				StageProps.road_lantern(b, edge)
			b.pine(out * 1.5, 0, b.dice.randf_range(46, 70), dark)
		&"place.ruins":
			if turn % 2 == 0:
				StageProps.broken_column(b, edge + side * 10.0, b.dice.randf_range(28, 84))
			else:
				StageProps.rock(b, out, b.dice.randf_range(6, 13), _light.lit(StageProps.STONE).darkened(0.12))
		&"place.river":
			if side > 0.0:
				StageProps.reeds(b, 70.0)
			elif turn % 2 == 0:
				StageProps.bush(b, out, b.dice.randf_range(9, 16), dark)
			else:
				b.pine(out * 1.3, 0, b.dice.randf_range(48, 76), dark)
		&"place.road":
			if turn % 2 == 0:
				StageProps.fence(b, edge + side * 10.0)
			if turn == 1:
				b.pine(out * 1.2, 0, b.dice.randf_range(50, 74), dark)
			elif turn == 3:
				StageProps.bush(b, out, b.dice.randf_range(8, 15), dark)
		_:
			b.pine(out * b.dice.randf_range(0.95, 1.7), 0, b.dice.randf_range(44, 92), dark)
			if turn == 1:
				StageProps.rock(b, edge + side * 6.0, b.dice.randf_range(5, 10), _light.ground.darkened(0.24))
