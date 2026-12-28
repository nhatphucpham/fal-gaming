class_name DisasterPainter
extends RefCounted
## Paints one kind of disaster (see StageDisasters.table). A painter names
## the layers it paints on in `get_layers` and gets a FxPen in the units of
## each: stage units, the feet at y 0; Layer.OVER is the whole frame.

## Back to front: over each layer of the backdrop, over each row of the
## crowd but the nearest (`StageDisaster.row_y`), over that one, before the
## cast, and over the frame.
enum Layer { FAR, MID, NEAR, GROUND, ROW, ROW_FRONT, FRONT, OVER }

## The ground meets the backdrop here.
const HORIZON: float = StageBrush.GROUND_TOP


func get_layers() -> Array[Layer]:
	return []


func paint(_pen: FxPen, _d: StageDisaster, _layer: Layer) -> void:
	pass


## Whether some are brought to a place without houses, to burn or fall.
func needs_houses() -> bool:
	return false


## What it does to the houses of the place.
func change_houses(_d: StageDisaster, _houses: Array[StageHouses.House]) -> void:
	pass


## How far the ground moves now, as a share of the frame's height.
func get_sway(_d: StageDisaster) -> Vector2:
	return Vector2.ZERO


## Its light on the cast.
func get_tint(_d: StageDisaster) -> Color:
	return Color.WHITE


## One that shakes: small when it is weak, never the same twice.
static func rumble(time: float, strength: float) -> Vector2:
	var swell := 0.65 + 0.35 * sin(time * 2.3) * sin(time * 0.9 + 1.0)
	return Vector2(sin(time * 47.0) + 0.6 * sin(time * 31.0 + 2.0), 0.55 * cos(time * 53.0) + 0.3 * sin(time * 23.0)) * strength * swell


## Fades towards the top or bottom of the frame.
static func veil(pen: FxPen, area: Rect2, top: Color, bottom: Color) -> void:
	var corners := PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)])
	top.a *= pen.alpha
	bottom.a *= pen.alpha
	pen.canvas.fill_gradient(corners, Vector2(0, area.position.y), Vector2(0, area.end.y), PackedFloat32Array([0.0, 1.0]), PackedColorArray([top, bottom]))


## Billows of dust or smoke without an outline, lit from above left.
static func billow(pen: FxPen, center: Vector2, radius: float, color: Color, strength: float) -> void:
	if radius <= 0.3 or strength <= 0.01:
		return
	pen.haze(center, radius * 1.25, color.darkened(0.16), strength)
	pen.haze(center + Vector2(-0.22, -0.28) * radius, radius * 0.8, color.lightened(0.12), strength * 0.75)
