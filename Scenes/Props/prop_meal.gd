class_name PropMeal
extends RefCounted
## Paints what a meal needs of the prop store: a table, a stool, a tray of
## dishes and a bowl of rice. They are the ones people sit at and eat from
## (SideBoard, SideMeal), here without anybody.

const _TRAY := Color("9c3b2a")


static func paint_table(brush: SideBrush, look: PropLook) -> void:
	SideBoard.paint_bare_table(brush, _get_view(look), 0.0)


static func paint_stool(brush: SideBrush, look: PropLook) -> void:
	SideBoard.paint_bare_stool(brush, _get_view(look), 0.0)


## A round lacquer tray with three dishes.
static func paint_meal(brush: SideBrush, look: PropLook) -> void:
	const HALF: float = 18.0
	const RIM: float = 2.6
	const MIDDLE := Vector2(44.0, -2.0)
	var lacquer := look.get_color(_TRAY)
	var flat := maxf(look.lying, 0.2)
	var foot := SideBrush.ellipse(Vector2(0.0, -HALF * flat * 0.5), Vector2(HALF - 1.4, (HALF - 1.4) * flat * 0.5))
	brush.draw(foot, lacquer.darkened(0.25), 2.2)
	var top := Vector2(0.0, -HALF * flat * 0.5 - RIM)
	brush.draw(SideBrush.ellipse(top, Vector2(HALF, HALF * flat * 0.5)), lacquer, 2.2)
	brush.fill(SideBrush.ellipse(top, Vector2(HALF - 1.6, (HALF - 1.6) * flat * 0.5)), lacquer.lightened(0.14))
	SideMeal.paint_dishes(brush, 1.0, 1.0, func(x: float, z: float) -> Vector2: return top + Vector2(x - MIDDLE.x, (z - MIDDLE.y) * flat * 0.5 + 1.0))


static func paint_rice_bowl(brush: SideBrush, _look: PropLook) -> void:
	SideMeal.paint_rice(brush, Transform2D(0.0, Vector2(0.0, -3.2)))


static func _get_view(look: PropLook) -> SideBoard.View:
	var view := SideBoard.View.new()
	view.nearer = look.lying
	return view
