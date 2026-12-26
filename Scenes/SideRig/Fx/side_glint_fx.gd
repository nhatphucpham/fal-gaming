class_name SideGlintFx
extends RefCounted
## Flashes of light: the wind of a kick, the click of a sword home in its
## scabbard, steel catching the light; steam off a cup.
## [codeblock]
## SideGlintFx.paint_click(canvas, SideFx.new(&"click", mouth), true)
## [/codeblock]

const _WIND := Color("ffd9c4")
const _STEEL_EDGE := Color("7fc9c0")


static func paint_swing(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const STEPS: int = 14
	if not is_front:
		return
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for index: int in STEPS + 1:
		var part := float(index) / STEPS
		var angle := -1.9 + 2.6 * part
		var point := Vector2(40.0 - cos(angle) * 44.0, sin(angle) * 46.0 + 10.0)
		outer.append(point)
		inner.append(point + Vector2(sin(part * PI) * 13.0 * (1.0 - fx.age / 8.0), 0.0))
	canvas.fill_strip(outer, inner, _WIND)


static func paint_click(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if not is_front:
		return
	var part := fx.age / 12.0
	for ray: int in 4:
		var way := Vector2.from_angle(ray * PI / 2.0 + 0.4)
		var from := 2.0 + 4.0 * part
		canvas.stroke([way * from, way * (from + 9.0 * (1.0 - part))], false, Color.WHITE, 1.6 * (1.0 - part))


static func paint_glint(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if not is_front:
		return
	var part := fx.age / 22.0
	var reach := 15.0 * pow(sin(PI * part), 0.6)
	var star := PackedVector2Array()
	for index: int in 8:
		star.append(Vector2.from_angle(index * PI / 4.0 + 0.5 * part) * reach * (0.16 if index % 2 == 1 else 1.0))
	if reach > 0.5:
		canvas.stroke(star, true, _STEEL_EDGE, 1.0)
		canvas.fill(star, Color.WHITE)


static func paint_steam(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	if not is_front:
		return
	for index: int in 2:
		var part := clampf(fx.age / 40.0 - index * 0.35, 0.0, 1.0)
		var from := Vector2(index * 2.4, -9.0 * part)
		var wisp := ShapeCanvas.smooth([from, from + Vector2(1.4, -2.4), from + Vector2(0.0, -4.6), from + Vector2(-1.2, -6.6), from + Vector2(0.6, -8.6)], 4)
		canvas.stroke(wisp, false, Color(Color.WHITE, 0.8 * sin(PI * part)), 1.2)
