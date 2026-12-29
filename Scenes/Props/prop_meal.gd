class_name PropMeal
extends RefCounted
## Paints what a meal needs of the prop store: a table, a stool, a tray of
## dishes and a bowl of rice. They are the ones people sit at and eat from
## (SideBoard, SideMeal), here without anybody.

const _TRAY := Color("9c3b2a")


static func paint_table(brush: SideBrush, look: PropLook) -> void:
	SideBoard.paint_bare_table(brush, _get_view(look), 0.0)


static func paint_stool(brush: SideBrush, look: PropLook) -> void:
	SideBoard.paint_bare_stool(brush, _get_view(look), 0.0, SideBoard.STOOL_HEIGHT + look.raised)


## A round lacquer tray with three dishes.
static func paint_meal(brush: SideBrush, look: PropLook) -> void:
	const HALF: float = 18.0
	const RIM: float = 2.6
	const STEPS: int = 36
	const MIDDLE := Vector2(44.0, -2.0)
	var lacquer := look.get_color(_TRAY)
	# In the hands its middle is what is held, and it shows its true slant.
	var flat := maxf(look.tilt * 2.0, look.lying) if look.is_held else maxf(look.lying, 0.2)
	var middle := Vector2(0.0, 0.0 if look.is_held else -HALF * flat * 0.5)
	var foot := SideBrush.ellipse(middle, Vector2(HALF - 1.4, (HALF - 1.4) * flat * 0.5), 0.0, STEPS)
	var top := middle - Vector2(0.0, RIM * look.get_flat())
	var rim := SideBrush.ellipse(top, Vector2(HALF, HALF * flat * 0.5), 0.0, STEPS)
	brush.draw(Geometry2D.convex_hull(foot + rim), lacquer.darkened(0.25), 2.2)
	brush.draw(rim, lacquer, 1.4)
	brush.fill(SideBrush.ellipse(top, Vector2(HALF - 1.6, (HALF - 1.6) * flat * 0.5), 0.0, STEPS), lacquer.lightened(0.14))
	var see := func(x: float, z: float) -> Vector2: return top + Vector2(x - MIDDLE.x, (z - MIDDLE.y) * flat * 0.5 + 1.0)
	if look.tilt <= 0.0:
		SideMeal.paint_dishes(brush, 1.0, 1.0, see)
		return
	for dish: Array in SideMeal.DISHES:
		_paint_full_bowl(brush, look, see.call(dish[0], dish[1]), dish[2], dish[3])


static func paint_rice_bowl(brush: SideBrush, look: PropLook) -> void:
	if look.tilt > 0.0:
		_paint_full_bowl(brush, look, Vector2.ZERO, 5.4, SideMeal.RICE)
		return
	SideMeal.paint_rice(brush, Transform2D(0.0, Vector2(0.0, -3.2)))


# Looked down on: `at` is where it stands.
static func _paint_full_bowl(brush: SideBrush, look: PropLook, at: Vector2, radius: float, food: Color) -> void:
	const HIGH: float = 0.9
	var foot := SideBrush.ellipse(at, Vector2(1.0, look.tilt) * radius * 0.45)
	var rim := at - Vector2(0.0, radius * HIGH * look.get_flat())
	var mouth := SideBrush.ellipse(rim, Vector2(1.0, look.tilt) * radius)
	brush.draw(Geometry2D.convex_hull(foot + mouth), SideMeal.CHINA, 1.7)
	brush.trim(mouth + PackedVector2Array([mouth[0]]), SideMeal.BLUE, 0.8)
	brush.draw(SideBrush.ellipse(rim, Vector2(1.0, look.tilt) * radius * 0.78), food, 0.8)
	brush.fill(SideBrush.ellipse(rim - Vector2(0.6, 0.6), Vector2(1.0, look.tilt) * radius * 0.4), food.lightened(0.18))


static func _get_view(look: PropLook) -> SideBoard.View:
	var view := SideBoard.View.new()
	view.spot = look.see
	if look.eye != null:
		# What is nearer to us lies back along the way it looks.
		view.sine = -look.eye.way
		view.cosine = 0.0
	return view
