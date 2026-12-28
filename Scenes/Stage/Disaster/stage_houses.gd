class_name StageHouses
extends RefCounted
## The houses of a place, whole, leaning, burnt or fallen. The backdrop
## paints them once with a StageBrush; when a disaster changes them,
## StageDisasters paints them again and again with a FxPen.

const WALL_HALF: float = 24.0
const WALL_TALL: float = 38.0
const ROOF_HALF: float = 36.0
const ROOF_TALL: float = 22.0
const CHAR := Color("1d1719")
## Where they stand, by place, on the backdrop's near layer.
const SPOTS: Dictionary[StringName, Array] = {&"place.village": [-142.0, -76.0, 82.0, 150.0]}
## Where some stand when a disaster needs houses and the place has none.
const BROUGHT: Array[float] = [-150.0, -76.0, 80.0, 154.0]
## In plain sight between them, for what happens to houses above all.
const MIDDLE_X: float = 3.0
const MIDDLE_INDEX: int = 4
## Halls and walls that have no room for a house.
const FULL_PLACES: Array[StringName] = [&"place.palace", &"place.gate", &"place.ruins", &"place.temple", &"place.tent", &"place.market", &"place.street", &"place.yard", &"place.falls", &"place.lotus", &"place.heaven", &"place.cave", &"place.lava", &"place.home", &"place.inn", &"place.study", &"place.chamber", &"place.dungeon", &"place.forge"]


class House:
	extends RefCounted
	var x: float
	var index: int
	## 0 whole to 1: black, and the roof down on the ground.
	var burnt: float = 0.0
	var fallen: float = 0.0
	## Sideways at the eaves, in stage units.
	var lean: float = 0.0
	## Carried off by water.
	var is_gone: bool = false


## `is_needed`: some even where usually none stand; `has_middle`: one more in
## the middle of any there are.
static func make(place_id: StringName, is_needed: bool = false, has_middle: bool = false) -> Array[House]:
	var houses: Array[House] = []
	var spots: Array = SPOTS.get(place_id, BROUGHT if is_needed and not FULL_PLACES.has(place_id) and not StagePlaces.PLAIN.has(place_id) else [])
	for x: float in spots + ([MIDDLE_X] if has_middle and not spots.is_empty() else []):
		var house := House.new()
		house.x = x
		house.index = houses.size()
		houses.append(house)
	return houses


static func paint_whole(brush: StageBrush) -> void:
	for house: House in make(&"place.village"):
		_paint(house, brush.light, brush.poly)


static func paint(pen: FxPen, house: House, light: StageLight) -> void:
	if not house.is_gone:
		_paint(house, light, pen.fill)


## Where the point (x, y) of a whole house is now, y up from the ground
## being negative.
static func place(house: House, x: float, y: float, is_roof: bool = false) -> Vector2:
	var fall := house.fallen
	if is_roof:
		# It comes down askew and lies on what is left of the walls.
		var turn := fall * (0.2 if house.index % 2 else -0.24)
		var from_eaves := Vector2(x, y + WALL_TALL - 4.0).rotated(turn)
		return Vector2(house.x + from_eaves.x + house.lean, from_eaves.y * (1.0 - 0.35 * fall) - lerpf(WALL_TALL - 4.0, 12.0, fall))
	var up := -y / WALL_TALL
	return Vector2(house.x + x + house.lean * up + fall * up * 7.0 * signf(x), y * (1.0 - 0.72 * fall))


# `fill`: func(points: PackedVector2Array, color: Color).
static func _paint(house: House, light: StageLight, fill: Callable) -> void:
	var wall := _burn(light.lit(Color("c9ae84")), house.burnt)
	var wood := _burn(light.lit(Palette.WOOD).darkened(0.2), house.burnt)
	var dark := _burn(light.near.darkened(0.3), house.burnt)
	_quad(house, -24.0, -38.0, 48.0, 38.0, wall, fill)
	for beam: float in [-24.0, -9.0, 9.0, 22.5]:
		_quad(house, beam, -38.0, 1.8, 38.0, wood, fill)
	_quad(house, -7.0, -28.0, 14.0, 28.0, dark, fill)
	_quad(house, 12.0, -28.0, 8.0, 9.0, Color("ffcf7a") if light.stars > 0.2 and house.burnt <= 0.0 and house.fallen <= 0.0 else dark, fill)
	_paint_roof(house, _burn(light.lit(Color("7d5a3c")), house.burnt), fill)


# An up-curved roof, as StageBrush.roof has it.
static func _paint_roof(house: House, color: Color, fill: Callable) -> void:
	const EAVES: float = -34.0
	var points := PackedVector2Array()
	for side: float in [-1.0, 1.0]:
		for step: int in 9:
			var t := (step if side < 0.0 else 8 - step) / 8.0
			points.append(place(house, side * lerpf(ROOF_HALF, ROOF_HALF * 0.42, t), EAVES - ROOF_TALL * pow(t, 1.7) - (1.0 - t) * (1.0 - t) * ROOF_TALL * 0.32, true))
	points.append(place(house, ROOF_HALF * 0.75, EAVES, true))
	points.append(place(house, -ROOF_HALF * 0.75, EAVES, true))
	fill.call(points, color)
	var ridge := PackedVector2Array()
	for corner: Vector2 in [Vector2(-0.44, -1.07), Vector2(0.44, -1.07), Vector2(0.44, -0.95), Vector2(-0.44, -0.95)]:
		ridge.append(place(house, corner.x * ROOF_HALF, EAVES + corner.y * ROOF_TALL, true))
	fill.call(ridge, color.lightened(0.12))


static func _quad(house: House, x: float, y: float, width: float, height: float, color: Color, fill: Callable) -> void:
	fill.call(PackedVector2Array([place(house, x, y), place(house, x + width, y), place(house, x + width, y + height), place(house, x, y + height)]), color)


static func _burn(color: Color, burnt: float) -> Color:
	return color.lerp(CHAR, burnt * 0.86)
