class_name SideMeal
extends RefCounted
## A meal: the dishes on a table (SideBoard), and the bowl of rice in the
## far hand with the chopsticks in the near one (SideProps.Held.RICE).
## [codeblock]
## SideMeal.paint(brush, subject)
## [/codeblock]

const _CHINA := Color("eaf6f0")
const _CHINA_DARK := Color("a9cfc4")
const _BLUE := Color("4c8fb4")
const _RICE := Color("fffaf0")
const _RICE_DARK := Color("d9cdb8")
const _BAMBOO := Color("c98d4e")
const _LINE: float = 2.2
## How far the chopsticks go from the palm, and from the far hand to where
## their tips are over its bowl.
const _TIP: float = 13.0
const _NEAR_BOWL: float = 16.0
## Each: its place on the table, along it and to the near side, how broad it
## is and what is in it.
const DISHES: Array[Array] = [
	[50.0, -7.0, 5.0, Color("c9713a")], [38.0, -6.0, 5.6, Color("6f9a4a")], [45.0, 5.0, 6.4, Color("d8a24c")],
]

## Where the near hand, with the chopsticks, and the far one are to the side.
const ASIDE: Array[float] = [9.0, -2.0]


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


## The bowl and the chopsticks, whose tips are in it.
static func paint(brush: SideBrush, s: SideSubject) -> void:
	paint_rice(brush, _get_bowl(s), paint_chopsticks.bind(brush, s))


static func paint_bowl(brush: SideBrush, s: SideSubject) -> void:
	paint_rice(brush, _get_bowl(s))


# Upright on the far palm, whatever the arm does, and tipped to the lips.
static func _get_bowl(s: SideSubject) -> Transform2D:
	var hand := s.at[SideRig.HA_B].lerp(s.at[SideRig.FI_B], 0.5)
	var size := SideProps.SIZE * s.frame.body.arm_scale
	const TIPPED: float = -0.35
	var tip := TIPPED * s.frame.face * absf(s.frame.cosine) * _get_raised(s.frame)
	return Transform2D(tip, Vector2(size, size), 0.0, hand + Vector2(1.0 * s.frame.face, -3.4))


## The bowl itself; `place`: its foot is 3.2 below that. `paint_inside`:
## paints what is behind its near rim, over the rice.
static func paint_rice(brush: SideBrush, place: Transform2D, paint_inside := Callable()) -> void:
	const BOWL_LINE: float = 1.7
	brush.draw(place * ShapeCanvas.smooth([Vector2(-4.4, -2.2), Vector2(-2.8, -4.6), Vector2(0.4, -5.4), Vector2(3.2, -4.4), Vector2(4.4, -2.2)], 8), _RICE, BOWL_LINE)
	brush.trim(place * PackedVector2Array([Vector2(-1.6, -3.6), Vector2(-0.6, -3.9)]), _RICE_DARK, 0.7)
	brush.trim(place * PackedVector2Array([Vector2(1.2, -3.3), Vector2(2.2, -3.0)]), _RICE_DARK, 0.7)
	if paint_inside.is_valid():
		paint_inside.call()
	var bowl := place * ShapeCanvas.smooth([Vector2(-5.4, -2.4), Vector2(-4.2, 1.2), Vector2(-2.0, 3.2), Vector2(2.0, 3.2), Vector2(4.2, 1.2), Vector2(5.4, -2.4)], 8)
	brush.add(bowl, _CHINA)
	brush.shade_area(place * PackedVector2Array([Vector2(-6, -3), Vector2(-3, -3), Vector2(-1.4, 1.6), Vector2(2, 4), Vector2(-6, 4)]), _CHINA_DARK)
	brush.flush(BOWL_LINE)
	brush.trim(place * PackedVector2Array([Vector2(-4.6, -0.9), Vector2(4.6, -0.9)]), _BLUE, 0.8)


## From the near palm to get_tip; thick in the hand and thin at the tips.
static func paint_chopsticks(brush: SideBrush, s: SideSubject) -> void:
	const END: float = 7.0
	const APART := Vector2(0.5, 1.3) ## At the tips and at the other end.
	var size := SideProps.SIZE * s.frame.body.arm_scale
	var hand := s.frame.local[SideRig.HA]
	var tip := get_tip(s.frame)
	var end := hand - (tip - hand).normalized() * END * size
	var aside := s.frame.aside[SideRig.HA]
	var tip_aside := s.frame.aside[SideRig.HA_B] * _get_nearness(tip, s.frame.local[SideRig.HA_B], _NEAR_BOWL * size)
	var end_aside := aside + (aside - tip_aside) * END / _TIP
	var from: Vector2 = s.project.call(end, end_aside)
	var to: Vector2 = s.project.call(tip, tip_aside)
	var across := (to - from).normalized().orthogonal() * size
	for side: float in [-1.0, 1.0]:
		brush.draw(SideBrush.limb(from + across * side * APART.y, to + across * side * APART.x, 0.85, 0.45), _BAMBOO, 1.3)


## Where the chopsticks end, in the space of `frame.local`. With USE from 1 to
## 2 that is from the near rim of a bowl at the lips to the lips, whatever the
## length of the arm.
static func get_tip(frame: SideFrame) -> Vector2:
	const RIM := Vector2(3.4, 0.6) ## From the lips.
	var v := frame.pose.v
	# They leave the fist at the other side than a blade.
	var way := -Vector2.from_angle(deg_to_rad(90.0 - v[SidePose.L] - v[SidePose.GRIP]))
	var size := SideProps.SIZE * frame.body.arm_scale
	var tip := frame.local[SideRig.HA] + way * _TIP * size
	return tip.lerp(frame.lips + RIM * size * clampf(2.0 - v[SidePose.USE], 0.0, 1.0), _get_raised(frame))


# 1 with the bowl at the lips.
static func _get_raised(frame: SideFrame) -> float:
	return clampf(frame.pose.v[SidePose.USE], 0.0, 1.0)


# 1 up to half of `reach` away, 0 from all of it on.
static func _get_nearness(point: Vector2, goal: Vector2, reach: float) -> float:
	return clampf(2.0 - 2.0 * point.distance_to(goal) / reach, 0.0, 1.0)
