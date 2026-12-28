class_name FilmLeader
extends Control
## The counting-down strip a film reel begins with, as the loading mark: a
## hand sweeps round once while the tool loads and the number falls from 3
## to 1. At progress 0 it is the picture in Assets/Boot/boot_splash.png, so
## the engine's own splash passes into it without a jump. Drawn around the
## middle, in design pixels.

const RADIUS: float = 190.0
const RING_GAP: float = 22.0
const CROSS: float = 290.0
const COUNT: int = 3
const NUMBER_FONT_SIZE: int = 230
const NAME_FONT_SIZE: int = 64
const PLACE_FONT_SIZE: int = 30
const NAME_Y: float = 400.0
const PLACE_Y: float = 448.0
## The whole mark sits a little above the middle, to leave its name room.
const LIFT: float = 90.0
const ARC_POINTS: int = 72

## 0 to 1.
var progress: float = 0.0:
	set(value):
		value = clampf(value, 0.0, 1.0)
		if value != progress:
			progress = value
			queue_redraw()


func _draw() -> void:
	var middle := (size / 2.0).floor() - Vector2(0, LIFT)
	var mesh := MeshCanvas.new()
	mesh.draw_circle(middle, RADIUS, StudioTheme.PANEL)
	if progress > 0.0:
		mesh.draw_colored_polygon(_get_wedge(middle), StudioTheme.RAISED)
	mesh.draw_line(middle - Vector2(CROSS, 0), middle + Vector2(CROSS, 0), StudioTheme.LINE, 2.0, true)
	mesh.draw_line(middle - Vector2(0, CROSS), middle + Vector2(0, CROSS), StudioTheme.LINE, 2.0, true)
	for radius: float in [RADIUS, RADIUS - RING_GAP]:
		mesh.draw_arc(middle, radius, 0.0, TAU, ARC_POINTS, StudioTheme.TEXT, 4.0, true)
	mesh.draw_line(middle, middle + Vector2.UP.rotated(TAU * progress) * RADIUS, StudioTheme.LAMP, 5.0, true)
	mesh.commit(get_canvas_item())
	var number := maxi(1, COUNT - int(progress * COUNT))
	var font := StudioTheme.BOLD
	var height := font.get_ascent(NUMBER_FONT_SIZE) - font.get_descent(NUMBER_FONT_SIZE)
	_write(str(number), middle.x, middle.y + height / 2.0, NUMBER_FONT_SIZE, StudioTheme.TEXT)
	_write("Falemag", middle.x, middle.y + NAME_Y, NAME_FONT_SIZE, StudioTheme.TEXT)
	_write(tr("BUTTON_STUDIO"), middle.x, middle.y + PLACE_Y, PLACE_FONT_SIZE, StudioTheme.TEXT_DIM)


func _get_wedge(middle: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array([middle])
	var steps := maxi(2, int(ARC_POINTS * progress))
	for index: int in steps + 1:
		points.append(middle + Vector2.UP.rotated(TAU * minf(progress, 0.999) * index / steps) * RADIUS)
	return points


func _write(text: String, center_x: float, baseline: float, font_size: int, color: Color) -> void:
	var width := StudioTheme.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(StudioTheme.BOLD, Vector2(roundf(center_x - width / 2.0), baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
