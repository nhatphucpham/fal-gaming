class_name SideGlintFx
extends RefCounted
## Flashes of light: the wind of a kick, the click of a sword home in its
## scabbard, a blow ringing on a shield, a point going in, steel catching the
## light; steam off a cup.
## [codeblock]
## SideGlintFx.paint_click(canvas, SideFx.new(&"click", mouth), true)
## [/codeblock]

const _WIND := Color("ffd9c4")
const _STEEL_EDGE := Color("7fc9c0")
const _SPARK := Color("ffb43d")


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


# A burst with sparks that fly ahead and fall.
static func paint_clang(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const POINTS: int = 16
	const SPARKS: int = 9
	if not is_front:
		return
	var part := fx.age / 18.0
	var shown := 1.0 - part * part
	var star := PackedVector2Array()
	for index: int in POINTS:
		var long := 3.4 if index % 2 == 1 else (9.0 if index % 4 != 0 else 13.0)
		star.append(Vector2.from_angle(index * PI / 8.0 + 0.2) * long * (1.0 - part) * (0.6 + 0.4 * minf(1.0, fx.age / 3.0)))
	if part < 0.95:
		canvas.fill(star, Color(Color.WHITE, shown))
	var flown := 1.0 - pow(1.0 - part, 3.0)
	for index: int in SPARKS:
		var way := Vector2.from_angle(-2.0 + index * 0.5 + 0.3 * SideFx.scatter(index))
		var from := 6.0 + (20.0 + 12.0 * SideFx.scatter(index + 3)) * flown
		var fallen := Vector2(0.0, 10.0 * part * part)
		canvas.stroke([way * from + fallen, way * (from + 7.0 * (1.0 - part)) + fallen], false, Color(_SPARK if index % 2 == 1 else Color.WHITE, shown), 1.8 * (1.0 - part))


# The air parting along a thrust, from ahead of the point back past the hand.
static func paint_pierce(canvas: ShapeCanvas, fx: SideFx, is_front: bool) -> void:
	const STEPS: int = 6
	if not is_front:
		return
	var part := fx.age / 9.0
	var length := 44.0 * (1.0 - 0.4 * part)
	var half := 3.4 * (1.0 - part)
	var edge := PackedVector2Array()
	for index: int in STEPS + 1:
		var tip_side := Vector2(24.0, 0.0).bezier_interpolate(Vector2(24.0, 0.0).lerp(Vector2(-length * 0.3, -half), 2.0 / 3.0), Vector2(-length * 1.4, -half * 0.4).lerp(Vector2(-length * 0.3, -half), 2.0 / 3.0), Vector2(-length * 1.4, -half * 0.4), float(index) / STEPS)
		edge.append(tip_side)
	var other := PackedVector2Array()
	for point: Vector2 in edge:
		other.append((point * Vector2(1.0, -1.0)).rotated(fx.angle))
	canvas.fill_strip(Transform2D(fx.angle, Vector2.ZERO) * edge, other, Color(Color.WHITE, 1.0 - part * part))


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
