class_name SideMeal
extends RefCounted
## A meal: the dishes on a table (SideBoard), and the bowl of rice in the
## far hand with the chopsticks in the near one (SideProps.Held.RICE).
## [codeblock]
## SideMeal.paint_bowl(brush, subject)
## [/codeblock]

const _CHINA := Color("eaf6f0")
const _CHINA_DARK := Color("a9cfc4")
const _BLUE := Color("4c8fb4")
const _RICE := Color("fffaf0")
const _RICE_DARK := Color("d9cdb8")
const _BAMBOO := Color("c98d4e")
const _LINE: float = 2.2
## Each: its place on the table, along it and to the near side, how broad it
## is and what is in it.
const DISHES: Array[Array] = [
	[50.0, -7.0, 5.0, Color("c9713a")], [38.0, -6.0, 5.6, Color("6f9a4a")], [45.0, 5.0, 6.4, Color("d8a24c")],
]


## `up`: how far they have come, 0..1; `see`: where a place on the table is
## seen, func(along: float, to the near side: float) -> Vector2.
static func paint_dishes(brush: SideBrush, size: float, up: float, see: Callable) -> void:
	const HIGH: float = 3.2
	var places := DISHES.map(func(dish: Array) -> Vector2: return see.call(dish[0], dish[1]))
	var order := range(DISHES.size())
	order.sort_custom(func(a: int, b: int) -> bool: return places[a].y < places[b].y)
	for index: int in order:
		var big := size * up
		var radius: float = DISHES[index][2] * big
		var middle: Vector2 = places[index]
		var rim := middle - Vector2(0.0, HIGH * big)
		var heap := PackedVector2Array([rim + Vector2(-radius * 0.86, 0.0), rim + Vector2(-radius * 0.45, -2.6 * big), rim + Vector2(radius * 0.1, -3.4 * big), rim + Vector2(radius * 0.55, -2.2 * big), rim + Vector2(radius * 0.86, 0.0)])
		brush.draw(ShapeCanvas.smooth(heap, 6), DISHES[index][3], _LINE)
		brush.draw(ShapeCanvas.smooth(PackedVector2Array([rim + Vector2(-radius, 0.0), rim + Vector2(radius, 0.0), middle + Vector2(radius * 0.5, 0.0), middle + Vector2(-radius * 0.5, 0.0)]), 1), _CHINA, _LINE)
		brush.trim(PackedVector2Array([rim + Vector2(-radius * 0.8, 1.1 * big), rim + Vector2(radius * 0.8, 1.1 * big)]), _BLUE, 0.7)


## Upright on the far palm, whatever the arm does.
static func paint_bowl(brush: SideBrush, s: SideSubject) -> void:
	var hand := s.at[SideRig.HA_B].lerp(s.at[SideRig.FI_B], 0.5)
	var size := SideProps.SIZE * s.frame.body.arm_scale
	paint_rice(brush, Transform2D(Vector2(size, 0.0), Vector2(0.0, size), hand + Vector2(1.0 * s.frame.face, -3.4)))


## The bowl itself; `place`: its foot is 3.2 below that.
static func paint_rice(brush: SideBrush, place: Transform2D) -> void:
	const BOWL_LINE: float = 1.7
	brush.draw(place * ShapeCanvas.smooth([Vector2(-4.4, -2.2), Vector2(-2.8, -4.6), Vector2(0.4, -5.4), Vector2(3.2, -4.4), Vector2(4.4, -2.2)], 8), _RICE, BOWL_LINE)
	brush.trim(place * PackedVector2Array([Vector2(-1.6, -3.6), Vector2(-0.6, -3.9)]), _RICE_DARK, 0.7)
	brush.trim(place * PackedVector2Array([Vector2(1.2, -3.3), Vector2(2.2, -3.0)]), _RICE_DARK, 0.7)
	var bowl := place * ShapeCanvas.smooth([Vector2(-5.4, -2.4), Vector2(-4.2, 1.2), Vector2(-2.0, 3.2), Vector2(2.0, 3.2), Vector2(4.2, 1.2), Vector2(5.4, -2.4)], 8)
	brush.add(bowl, _CHINA)
	brush.shade_area(place * PackedVector2Array([Vector2(-6, -3), Vector2(-3, -3), Vector2(-1.4, 1.6), Vector2(2, 4), Vector2(-6, 4)]), _CHINA_DARK)
	brush.flush(BOWL_LINE)
	brush.trim(place * PackedVector2Array([Vector2(-4.6, -0.9), Vector2(4.6, -0.9)]), _BLUE, 0.8)


## `place`: in the near palm, x where they point.
static func paint_chopsticks(brush: SideBrush, place: Transform2D) -> void:
	for stick: Array in [[Vector2(-7.0, -1.8), Vector2(13.0, -0.4)], [Vector2(-7.0, 0.6), Vector2(13.0, 0.4)]]:
		var points := place * PackedVector2Array(stick)
		brush.trim(points, SideBrush.INK, 2.3)
		brush.trim(points, _BAMBOO, 1.0)
