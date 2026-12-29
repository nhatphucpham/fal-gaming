class_name SideMuscle
extends RefCounted
## Shapes of a strong body: bones covered by muscle, limbs that bend without
## a corner, and the light on them. Marks along a bone go from 0 at its start
## to 1 at its end.

## Lit from above on the right: where an upper arm's and a forearm's soft
## shade, deep shade, light spots and crease run, as shares of the width.
const UPPER: Dictionary = {
	"mid": [Vector2(-0.3, -0.2), Vector2(0.1, -0.1), Vector2(0.3, 0.2), Vector2(0.42, 0.62), Vector2(0.52, 0.12), Vector2(0.68, -0.1), Vector2(0.84, 0.1), Vector2(1.02, 0.24), Vector2(1.2, 0.3)],
	"dark": [Vector2(-0.3, -0.7), Vector2(0.1, -0.56), Vector2(0.3, -0.26), Vector2(0.42, 0.2), Vector2(0.5, -0.32), Vector2(0.68, -0.56), Vector2(0.86, -0.34), Vector2(1.02, -0.16), Vector2(1.2, -0.1)],
	"light": [Vector4(0.08, 0.42, 0.13, 0.26), Vector4(0.64, 0.4, 0.12, 0.2)],
	"crease": [Vector2(0.42, 0.2), Vector2(0.56, -0.2), Vector2(0.72, -0.3), Vector2(0.88, -0.1)],
}
const FORE: Dictionary = {
	"mid": [Vector2(-0.2, 0.1), Vector2(0.04, 0.3), Vector2(0.2, -0.02), Vector2(0.4, 0.14), Vector2(0.7, 0.4)],
	"dark": [Vector2(-0.2, -0.3), Vector2(0.04, -0.1), Vector2(0.2, -0.5), Vector2(0.4, -0.34), Vector2(0.7, 0.0)],
	"light": [Vector4(0.22, 0.46, 0.1, 0.2)],
	"crease": [Vector2(0.04, 0.26), Vector2(0.2, 0.02), Vector2(0.42, 0.1)],
}
const _WARM_LIGHT := Color("ffe9cf")


## A bone's flesh: each mark is how far along, then how thick on the side it
## bends to and on the other. `side`: 1 when it bends ahead. `girth` scales
## the thickness.
static func flesh(a: Vector2, b: Vector2, marks: Array, side: float, girth: float = 1.0) -> PackedVector2Array:
	var across := (b - a).normalized().orthogonal() * side * girth
	var points := PackedVector2Array()
	for mark: Vector3 in marks:
		points.append(a.lerp(b, mark.x) + across * mark.y)
	for index: int in range(marks.size() - 1, -1, -1):
		points.append(a.lerp(b, marks[index].x) - across * marks[index].z)
	return SideBrush.blob(points)


## Flesh as thick on both sides.
static func even_flesh(a: Vector2, b: Vector2, marks: Array, girth: float) -> PackedVector2Array:
	return flesh(a, b, marks.map(func(mark: Vector3) -> Vector3: return Vector3(mark.x, (mark.y + mark.z) / 2.0, (mark.y + mark.z) / 2.0)), 1.0, girth)


## One curved tube from `a` through the joint `b` to `c`; `widths` are
## (how far along, half width) with the joint at 0.5.
static func hose(a: Vector2, b: Vector2, c: Vector2, widths: Array, soft: float = 0.1, girth: float = 1.0) -> PackedVector2Array:
	var bend := b.lerp(a.lerp(c, 0.5), soft)
	var width := func(t: float) -> float: return girth * _get_width(widths, t)
	var tube := SideBrush.band(PackedVector2Array([a, a.lerp(bend, 0.5), bend, bend.lerp(c, 0.5), c]), width, width, 8).get_outline()
	# Bent hard the tube crosses itself; limbs inside keep it whole.
	var at := func(t: float) -> float: return girth * _get_width(widths, t)
	var parts: Array[PackedVector2Array] = [tube, SideBrush.limb(a, bend, at.call(0.0) * 0.9, at.call(0.5) * 0.9), SideBrush.limb(bend, bend.lerp(c, 0.4), at.call(0.5) * 0.9, at.call(0.7) * 0.8)]
	return SideBrush.join(parts)[0]


static func _get_width(widths: Array, t: float) -> float:
	var index := 1
	while index < widths.size() - 1 and widths[index].x < t:
		index += 1
	var from: Vector2 = widths[index - 1]
	var to: Vector2 = widths[index]
	return lerpf(from.y, to.y, smoothstep(from.x, to.x, t))


## Shades a bone's muscles inside `area`. `radius`: half width at its start
## and end. `from`: the outer edge stays skin up to there.
static func shade(brush: SideBrush, a: Vector2, b: Vector2, area: PackedVector2Array, radius: Vector2, muscles: Dictionary, skin: Color, dark: Color, from: float = -1.0) -> void:
	const SHORTEST: float = 5.0
	if brush.is_plain or a.distance_to(b) < SHORTEST:
		return
	var across := (b - a).normalized().orthogonal() * -1.0
	if across.x * 0.8 - across.y * 0.6 < 0.0:
		across = -across
	var at := func(t: float, share: float) -> Vector2:
		return a.lerp(b, t) + across * share * lerpf(radius.x, radius.y, clampf(t, 0.0, 1.0))
	brush.canvas.push_clip(area)
	brush.fill(_get_shade(muscles["mid"], at, from), skin.lerp(dark, 0.42))
	brush.fill(_get_shade(muscles["dark"], at, from), dark)
	for spot: Vector4 in muscles["light"]:
		if spot.x > from:
			brush.fill(SideBrush.blob(PackedVector2Array([at.call(spot.x - spot.z, spot.y), at.call(spot.x, spot.y + spot.w), at.call(spot.x + spot.z, spot.y), at.call(spot.x, spot.y - spot.w)])), skin.lerp(_WARM_LIGHT, 0.4))
	var crease := PackedVector2Array()
	for mark: Vector2 in muscles["crease"]:
		crease.append(at.call(mark.x, mark.y))
	brush.trim(SideBrush.curve(crease), dark.lerp(SideBrush.INK, 0.25), 0.8)
	brush.canvas.pop_clip(1)


static func _get_shade(marks: Array, at: Callable, from: float) -> PackedVector2Array:
	const OUTSIDE: float = -2.4
	var edge := PackedVector2Array()
	for mark: Vector2 in marks:
		edge.append(at.call(mark.x, -1.4 if mark.x < from else mark.y))
	var points := PackedVector2Array([at.call(marks[0].x, OUTSIDE)])
	points.append_array(SideBrush.curve(edge))
	points.append(at.call(marks[-1].x, OUTSIDE))
	return points
