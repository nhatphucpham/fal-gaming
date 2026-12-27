class_name FxEyes
extends RefCounted
## Paints eyes that change: the light around them on the figure, and the
## close-up that tears across the frame while they do (SideEyes paints the
## eyes themselves). The whole effect: into the face, a blink, the new eyes,
## the close-up, and out again.

const _CHANGE_SEC: float = 0.95
const CLOSE_UP_AT_SEC: float = 1.75
const CLOSE_UP_SEC: float = 2.6
const _FLAMES: Array[Array] = [[1.0, Color("e24f2a")], [0.68, Color("ff962c")], [0.4, Color("ffe27a")]]
## In the close-up: when the lids are shut and the new eye opens.
const _OPENS_SEC: float = 0.92
## The corners of the eye, and its iris; the frame is 100 of these wide.
const _LEFT: float = -33.0
const _RIGHT: float = 31.0
const _IRIS := Vector2(1.5, -0.6)
const _BRIDGE_SHADE := "M60-40Q42-26 45-6Q48 8 56 14L60 40L400 40L400-40Z"


## When the eyes change in an effect of `seconds`.
static func get_change_sec(seconds: float) -> float:
	return minf(_CHANGE_SEC, seconds * 0.3)


func eyes(pen: FxPen, p: FxShot) -> void:
	var age := p.time - get_change_sec(p.seconds)
	if age < 0.0 or p.actor == null:
		return
	var eyes_id := p.effect.eyes_id
	var glow: Color = SideEyes.get_colors(eyes_id)[SideEyes.GLOW]
	var strength := 0.25 if eyes_id == SideEyes.SOULLESS else 1.0
	pen.alpha *= 1.0 - FxPen.part(p.time, p.seconds - 0.5, p.seconds)
	for spot: Vector3 in p.actor.get_eye_spots():
		var center := p.home.affine_inverse() * Vector2(spot.x, spot.y)
		var radius := spot.z / p.home.y.length()
		pen.glow(center, radius * (6.0 + 5.0 * (1.0 - FxPen.part(age, 0.0, 0.4))), glow, (0.6 + 0.12 * sin(p.time * 11.0)) * strength)
		if eyes_id == SideEyes.SOULLESS:
			continue
		pen.glow(center, radius * 16.0, glow, 0.35, 0.12)
		if eyes_id == &"eyes.fire":
			_paint_flames(pen, p, center + Vector2(-radius, 0), radius)
		if age < 0.4:
			pen.star(center, radius * 9.0 * (1.0 - age / 0.4), 4, 0.06, 0.0, Color.WHITE)


# Fire runs out of the corner of the eye.
func _paint_flames(pen: FxPen, p: FxShot, corner: Vector2, radius: float) -> void:
	for layer: Array in _FLAMES:
		var share: float = layer[0]
		for index: int in 3:
			pen.at(corner + Vector2(-radius * index * 0.2, -radius * 0.3 * index), -(0.95 - index * 0.2))
			pen.tongue(Vector2.ZERO, radius * (6.4 - index) * share * (1.0 + 0.15 * sin(p.time * 10.0 + index * 2)), radius * 0.95 * share, p.time * 11.0 + index * 2, 0.0, layer[1])
	pen.home()


## A slanted strip opens across the frame, the eye in it blinks and turns.
func eyes_over(pen: FxPen, p: FxShot) -> void:
	var t := p.time - CLOSE_UP_AT_SEC
	if t < 0.0 or t >= CLOSE_UP_SEC or p.is_brief or p.tones.is_empty():
		return
	var open := FxPen.out(t / 0.18) * (1.0 - FxPen.ease_in(FxPen.part(t, CLOSE_UP_SEC - 0.2, CLOSE_UP_SEC)))
	if open <= 0.01:
		return
	var is_new := t >= _OPENS_SEC - 0.07
	var colors := SideEyes.get_colors(p.effect.eyes_id)
	var is_alive := is_new and p.effect.eyes_id != SideEyes.SOULLESS
	var frame := p.frame
	var unit := minf(frame.size.x * 0.94, frame.size.y * 1.25) / 100.0
	var center := Vector2(frame.get_center().x, frame.position.y + frame.size.y * 0.46)
	var half := 31.0 * unit * open
	pen.rect(frame, Color(0.05, 0.03, 0.08, 0.72 * open))
	pen.fill(_get_strip(frame, center.y, half + 1.6 * unit), colors[SideEyes.GLOW] if is_alive else Color.WHITE)
	pen.fill(_get_strip(frame, center.y, half + 0.6 * unit), FxPen.INK)
	var strip := _get_strip(frame, center.y, half)
	pen.fill(strip, p.tones[0])
	pen.canvas.push_clip(strip)
	var tremble := 0.9 * (1.0 - (t - _OPENS_SEC) / 0.35) if is_new and t < _OPENS_SEC + 0.35 else 0.0
	var size := unit * (1.0 + 0.045 * t)
	pen.at(center + Vector2(sin(t * 90.0) * tremble, 1.0 + cos(t * 70.0) * tremble) * unit, 0.0, Vector2(size, size))
	_paint_face(pen, p, t, is_new, is_alive, colors)
	pen.canvas.pop_clip(1)
	pen.home()
	if is_alive and t >= _OPENS_SEC and t < _OPENS_SEC + 0.16:
		pen.rect(frame, Color(colors[SideEyes.LIGHT], 0.75 * (1.0 - (t - _OPENS_SEC) / 0.16)))


static func _get_strip(frame: Rect2, y: float, half: float) -> PackedVector2Array:
	var slant := 0.07 * frame.size.x
	var left := frame.position.x - 10.0
	var right := frame.end.x + 10.0
	return PackedVector2Array([Vector2(left, y - half + slant), Vector2(right, y - half - slant), Vector2(right, y + half - slant), Vector2(left, y + half + slant)])


func _paint_face(pen: FxPen, p: FxShot, t: float, is_new: bool, is_alive: bool, colors: Array) -> void:
	var skin_dark := p.tones[1]
	var hair := p.tones[2]
	var since := maxf(0.0, t - _OPENS_SEC)
	pen.path(_BRIDGE_SHADE, Color(skin_dark, 0.55))
	pen.oval(Vector2(-1, -9), Vector2(40, 17), Color(skin_dark, 0.38))
	if is_alive:
		pen.glow(Vector2.ZERO, 58.0, colors[SideEyes.GLOW], 0.75 * clampf(since * 5.0, 0.0, 1.0), 0.8)
	var lids := _get_lids(t)
	var shut := 1.0 - clampf(lids, 0.0, 1.0)
	var upper := _get_upper_lid(lids)
	var tall := 18.5 * lids
	var low := 11.5 * lids
	var corner := 2.0 + shut
	if lids > 0.03:
		var opening := upper.duplicate()
		opening.append_array(_curve(upper[-1], Vector2(20, 4.0 + low * 0.95), Vector2(-16, 5.0 + low * 1.15), Vector2(_LEFT, corner)).slice(1, -1))
		_paint_eyeball(pen, p, t, opening, upper, is_new, colors)
	if shut < 0.85:
		pen.line(_curve(Vector2(_RIGHT - 3.0, 5.0 + low * 0.1), Vector2(18, 5.0 + low * 0.95), Vector2(-14, 5.4 + low * 1.12), Vector2(_LEFT + 8.0, 4.0 + low * 0.55)), Color(FxPen.INK, 0.85), 1.2)
	pen.line(upper, FxPen.INK, 4.4)
	_paint_lash(pen, corner, tall, 5.0 * shut)
	pen.line(_curve(Vector2(_LEFT + 3.0, -7.0 - tall * 0.32), Vector2(-20, -6.0 - tall * 0.95), Vector2(8, -7.0 - tall * 1.12), Vector2(_RIGHT - 3.0, -4.0 - tall * 0.36)), skin_dark, 1.2)
	_paint_brow(pen, hair, 3.5 if is_alive else 0.0)
	_paint_hair(pen, hair)
	if is_alive:
		_paint_light(pen, p, t, since, colors)


# How far the lids are open: a last look, a blink, wide awake.
static func _get_lids(t: float) -> float:
	if t < 0.62:
		return 1.0
	if t < _OPENS_SEC:
		return 1.0 - FxPen.out((t - 0.62) / 0.13)
	return FxPen.spring((t - _OPENS_SEC) / 0.26) * 1.08


static func _get_upper_lid(lids: float) -> PackedVector2Array:
	var open := clampf(lids, 0.0, 1.0)
	var drop := 9.0 * (1.0 - open)
	var tall := 18.5 * lids
	return _curve(Vector2(_LEFT, 3.0 - open), Vector2(-24, 3.0 - tall * 1.2 + drop), Vector2(10, 3.0 - tall * 1.5 + drop), Vector2(_RIGHT, 4.5 - 2.5 * open))


func _paint_eyeball(pen: FxPen, p: FxShot, t: float, opening: PackedVector2Array, upper: PackedVector2Array, is_new: bool, colors: Array) -> void:
	const RADIUS: float = 14.6
	var is_demon := p.effect.eyes_id == &"eyes.demon"
	pen.fill(opening, colors[SideEyes.WHITE] if is_new else SidePalette.EYE_WHITE)
	pen.canvas.push_clip(opening)
	if is_new and is_demon:
		for index: int in 12:
			var vein := PackedVector2Array()
			for step: int in 4:
				vein.append(_IRIS + Vector2.from_angle(index * 0.52 + 0.12 * sin(index * 3.0 + step * 2)) * (16.0 + step * 6.0) * Vector2(1.0, 0.7))
			pen.line(vein, Color(0.78, 0.08, 0.16, 0.75), 0.6)
	var radius := RADIUS * (1.0 + 0.2 * (1.0 - clampf((t - _OPENS_SEC) / 0.3, 0.0, 1.0)) if is_new else 1.0)
	var before := pen.canvas.transform
	pen.canvas.transform = before * Transform2D(0.0, Vector2(radius, radius * 1.06), 0.0, _IRIS)
	if is_new:
		SideEyes.paint_iris(pen.canvas, p.effect.eyes_id, t, true)
		pen.canvas.transform = before
	else:
		pen.dot(Vector2.ZERO, 1.0, p.tones[3])
		pen.oval(Vector2(0.06, -0.06), Vector2(0.56, 0.63), FxPen.INK)
		pen.canvas.transform = before
		pen.hoop(_IRIS, Vector2(RADIUS, 15.5), 1.1, FxPen.INK)
	if not is_new or p.effect.eyes_id != SideEyes.SOULLESS:
		pen.dot(_IRIS + Vector2(-5.6, -6.4), 3.3, Color.WHITE)
		pen.dot(_IRIS + Vector2(5.4, 6.2), 1.5, Color(1, 1, 1, 0.85))
	# The upper lid's shadow on the eye.
	var shade := Transform2D(0.0, Vector2(0, 4.6)) * upper
	shade.append_array([Vector2(60, -40), Vector2(-60, -40)])
	pen.fill(shade, Color(FxPen.INK, 0.3))
	pen.canvas.pop_clip(1)


func _paint_lash(pen: FxPen, y: float, tall: float, drop: float) -> void:
	var lash := PackedVector2Array([Vector2(_LEFT + 9.0, y - 4.0 - tall * 0.28 + drop)])
	SideOutline.add_curve(lash, Vector2(_LEFT - 1.0, y - 4.0 + drop * 0.6), Vector2(_LEFT - 11.0, y - 7.0 + drop * 1.6))
	SideOutline.add_curve(lash, Vector2(_LEFT - 6.0, y - 1.5 + drop * 0.6), Vector2(_LEFT - 9.0, y + 1.5 + drop * 0.4))
	SideOutline.add_curve(lash, Vector2(_LEFT - 1.0, y + 4.0), Vector2(_LEFT + 5.0, y + 1.5))
	pen.fill(lash, FxPen.INK)


func _paint_brow(pen: FxPen, hair: Color, frown: float) -> void:
	var brow := PackedVector2Array([Vector2(_LEFT - 6.0, -17.0 - frown * 0.6)])
	SideOutline.add_curve(brow, Vector2(-8, -33.0 - frown * 0.4), Vector2(_RIGHT + 3.0, -17.0 + frown))
	SideOutline.add_curve(brow, Vector2(-4, -26.0 - frown * 0.2), Vector2(_LEFT - 5.8, -16.6 - frown * 0.6))
	pen.inked(brow, hair, 1.0, hair)


func _paint_hair(pen: FxPen, hair: Color) -> void:
	pen.rect(Rect2(-400, -60, 346, 120), hair)
	pen.path("M-65-44Q-51-6-53 44Q-43-4-47.4-44Z", hair)
	pen.path("M-49-44Q-40-6-39 44Q-37-4-39.4-44Z", hair)


# Light runs out of the eye.
func _paint_light(pen: FxPen, p: FxShot, t: float, since: float, colors: Array) -> void:
	if p.effect.eyes_id == &"eyes.fire":
		var before := pen.canvas.transform
		for layer: Array in _FLAMES:
			var share: float = layer[0]
			for index: int in 5:
				pen.canvas.transform = before * Transform2D(-1.0 + index * 0.13, Vector2(_LEFT + 3.0 - index * 1.2, 1.0 - index * 2.2))
				pen.tongue(Vector2.ZERO, (30.0 - index * 3.0) * share * (1.0 + 0.14 * sin(t * 10.0 + index * 2)), (4.6 - index * 0.4) * share, t * 11.0 + index * 2, 0.0, Color(layer[1], clampf(since * 4.0, 0.0, 1.0)))
		pen.canvas.transform = before
	pen.glow(Vector2(1.5, 0), 34.0, colors[SideEyes.GLOW], 0.4 + 0.12 * sin(t * 12.0))
	for index: int in 12:
		var s := fposmod(t * 0.8 + FxPen.rnd(index), 1.0)
		pen.dot(Vector2((FxPen.rnd(index + 3) - 0.5) * 96.0 + 6.0 * s, 18.0 - 52.0 * s * (0.6 + FxPen.rnd(index + 7))), 1.1, Color(colors[SideEyes.LIGHT], FxPen.swell(s)))
	if since < 0.5:
		var left := 1.0 - since / 0.5
		pen.star(Vector2(1.5, 0), 64.0 * (0.5 + 0.5 * left), 4, 0.05, 0.0, Color(1, 1, 1, left))
		for side: float in [-1.0, 1.0]:
			pen.streak(Vector2(1.5, 0), Vector2(side * 74.0, 0), 2.4 * left, Color(1, 1, 1, left))


static func _curve(from: Vector2, first: Vector2, second: Vector2, to: Vector2) -> PackedVector2Array:
	const STEPS: int = 18
	var points := PackedVector2Array()
	for step: int in STEPS + 1:
		points.append(from.bezier_interpolate(first, second, to, float(step) / STEPS))
	return points
