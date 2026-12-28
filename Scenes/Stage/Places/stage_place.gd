class_name StagePlace
extends RefCounted
## One place a screenplay can be set in, with everything it takes to show it
## from any side: its layers seen from the stage's side, what stands beside a
## road through it and what lies there from above. Each is a script in this
## folder, registered in StagePlaces.OWN.
## [codeblock]
## StagePlaces.find(&"place.market").paint(StageBackdrop.NEAR, brush)
## [/codeblock]

## Behind the ground's far end, things stand at this height: what is lower of
## the three layers there, the ground hides.
const FOOT: float = -9.0
## The far end of the ground and its front, as distances from the eye; the
## cast is at 1.
const _FARTHEST: float = 3.0
const _NEAREST: float = 0.3


func paint(depth: int, b: StageBrush) -> void:
	match depth:
		StageBackdrop.FAR:
			paint_far(b)
		StageBackdrop.MID:
			paint_middle(b)
		StageBackdrop.NEAR:
			paint_near(b)
		StageBackdrop.GROUND:
			paint_ground(b)


func paint_far(_b: StageBrush) -> void:
	pass


func paint_middle(_b: StageBrush) -> void:
	pass


func paint_near(_b: StageBrush) -> void:
	pass


## Flat, with nothing tall on it: the crowd walks there.
func paint_ground(b: StageBrush) -> void:
	b.floor_plane(b.light.ground)


## At a station of StageAvenue, on one `side` (-1 left, 1 right) of a road
## `half` as wide; `turn` runs from 0 to 3 from station to station. Feet at y 0.
func paint_roadside(_b: StageBrush, _half: float, _side: float, _turn: int) -> void:
	pass


## A thing of StageAerial with its feet at `at`, in a row that lies `row`
## behind (below 0) or before the stage's line.
func paint_from_above(_b: StageBrush, _aerial: StageAerial, _at: Vector2, _turn: int, _row: float) -> void:
	pass


## Seen along the road, how large the layer behind the road's end is.
func get_end_scale() -> float:
	return 0.8


# --- For the painters ---

static func _fill(b: StageBrush, color: Color) -> void:
	b.quad(-StageBrush.REACH, -StageBrush.REACH, StageBrush.REACH * 2.0, StageBrush.REACH * 2.0, color)


## From edge to edge.
static func _band(b: StageBrush, y: float, height: float, color: Color) -> void:
	b.quad(-StageBrush.REACH, y, StageBrush.REACH * 2.0, height, color)


## Rows of slabs on the ground, `step` as long as they are apart; `wide`
## between the joints that run away from us, 0 for none.
static func lay_slabs(b: StageBrush, color: Color, step: float, wide: float, is_staggered: bool = false) -> void:
	var near := _NEAREST
	var row := 0
	while near < _FARTHEST:
		var far := near + step
		var y := _get_y(near)
		var up := _get_y(minf(far, _FARTHEST))
		_joint(b, Vector2(-StageBrush.REACH, y), Vector2(StageBrush.REACH, y), color)
		if wide > 0.0:
			var most := ceili(StageBrush.REACH / wide / StageBrush.get_size_at(up))
			for index: int in range(-most, most + 1):
				var x := (index + (0.5 if is_staggered and row % 2 == 1 else 0.0)) * wide
				_joint(b, Vector2(StageBrush.get_x_at(x, y), y), Vector2(StageBrush.get_x_at(x, up), up), color)
		near = far
		row += 1


## Boards that run away from us.
static func lay_boards(b: StageBrush, color: Color, wide: float) -> void:
	var top := StageBrush.GROUND_TOP
	var most := ceili(StageBrush.REACH / wide / StageBrush.get_size_at(top))
	for index: int in range(-most, most + 1):
		var x := index * wide
		_joint(b, Vector2(StageBrush.get_x_at(x, top), top), Vector2(StageBrush.get_x_at(x, 90.0), 90.0), color)
		# Where one board ends and the next begins.
		var end := b.dice.randf_range(top + 2.0, 40.0)
		_joint(b, Vector2(StageBrush.get_x_at(x, end), end), Vector2(StageBrush.get_x_at(x + wide, end), end), color)


static func _joint(b: StageBrush, from: Vector2, to: Vector2, color: Color) -> void:
	b.crease(from, to, 0.8 * StageBrush.get_size_at(from.y), 0.8 * StageBrush.get_size_at(to.y), color)


## Somewhere on the ground; whatever is there is StageBrush.get_size_at() as
## large.
static func pick_spot(b: StageBrush) -> Vector2:
	var y := _get_y(lerpf(0.5, 2.8, b.dice.randf()))
	return Vector2(b.dice.randf_range(-200, 200), y)


static func _get_y(distance: float) -> float:
	return StageBrush.EYE_Y * (1.0 - 1.0 / distance)
