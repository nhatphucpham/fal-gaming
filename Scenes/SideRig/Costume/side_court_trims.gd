class_name SideCourtTrims
extends RefCounted
## What makes a robe an emperor's: a great dragon, clouds, a belt of plaques
## and the sea at the hem. Places are SideClothChart's.
## [codeblock]
## SideCourtTrims.dragon_round(on, cloth, Vector2(0.45, 0.0), 0.3)
## [/codeblock]

const _GOLD := Color("ffdf82")
const _DARK := Color("7c2a22")
const _RED := Color("b32d2b")
const _JADE := Color("bfe3c8")
const _NAVY := Color("26305c")
const _TEAL := Color("4f93a8")
const _FOAM := Color("f6efdc")

## Of the dragon in its round, places 1 from the middle: across, then down.
## It looks left, its body lies round the pearl.
const _HEAD: Array[Vector2] = [
	Vector2(0.4, -0.2), Vector2(0.78, -0.3), Vector2(0.44, -0.4), Vector2(0.72, -0.58), Vector2(0.3, -0.52), Vector2(0.48, -0.86), Vector2(0.1, -0.58), Vector2(0.06, -0.86),
	Vector2(-0.06, -0.56), Vector2(-0.3, -0.42), Vector2(-0.52, -0.52), Vector2(-0.68, -0.36), Vector2(-0.52, -0.26), Vector2(-0.12, -0.24), Vector2(-0.46, -0.06), Vector2(-0.14, 0.0), Vector2(0.2, -0.04),
]
const _EYE := Vector2(-0.04, -0.4)
const _PEARL := Vector2(-0.12, 0.3)
## The spine and half the body's width there.
const _SPINE: Array[Vector3] = [Vector3(0.24, -0.16, 0.2), Vector3(0.58, 0.1, 0.18), Vector3(0.5, 0.52, 0.16), Vector3(0.06, 0.74, 0.13), Vector3(-0.42, 0.66, 0.1), Vector3(-0.7, 0.34, 0.07), Vector3(-0.62, 0.06, 0.02)]
const _CLAWS: Array[Array] = [[Vector2(0.46, 0.2), Vector2(0.2, 0.18), Vector2(0.22, 0.36)], [Vector2(0.02, 0.7), Vector2(-0.12, 0.54)], [Vector2(-0.6, 0.5), Vector2(-0.42, 0.4)]]


## A golden dragon in a red round, playing with a pearl. `radius` is in
## parts of the cloth's height; it is as wide as it is tall.
static func dragon_round(on: SideCostumePainter, cloth: SideClothChart, middle: Vector2, radius: float) -> void:
	const EDGE_ON: float = 0.3
	const RIM: int = 24
	if cloth.get_lead(middle) < EDGE_ON:
		return
	var tall := (cloth.at(middle + Vector2(radius, 0.0)) - cloth.at(middle)).length()
	var put := func(places: Array) -> Array[Vector2]:
		var out: Array[Vector2] = []
		for place: Vector2 in places:
			out.append(middle + Vector2(place.y * radius, signf(place.x) * cloth.get_degrees(middle.x, absf(place.x) * tall)))
		return out
	var rim: Array[Vector2] = []
	for step: int in RIM:
		rim.append(Vector2.from_angle(TAU * step / RIM))
	on.field(cloth, put.call(rim.map(func(at: Vector2) -> Vector2: return at * 1.08)), _GOLD)
	on.field(cloth, put.call(rim), _DARK)
	for claw: Array in _CLAWS:
		on.line(cloth, put.call(claw), _GOLD, tall * 0.09 / on.unit)
	on.field(cloth, put.call(_get_body()), _GOLD)
	on.field(cloth, put.call(_HEAD), _GOLD)
	var marks: Array[Vector2] = put.call([_EYE, _PEARL])
	on.dot(cloth, marks[0], tall * 0.07 / on.unit, _DARK, false)
	on.dot(cloth, marks[1], tall * 0.14 / on.unit, _FOAM, false)


# Tapering to the tail, with a crest along its outer side.
static func _get_body() -> Array[Vector2]:
	const PER_PART: int = 3
	var spine := PackedVector2Array()
	var halves := PackedFloat32Array()
	for mark: Vector3 in _SPINE:
		spine.append(Vector2(mark.x, mark.y))
	spine = ShapeCanvas.smooth(spine, PER_PART)
	for index: int in spine.size():
		var place := float(index) / (spine.size() - 1) * (_SPINE.size() - 1)
		var part := mini(int(place), _SPINE.size() - 2)
		halves.append(lerpf(_SPINE[part].z, _SPINE[part + 1].z, place - part) * 0.8)
	var outer: Array[Vector2] = []
	var inner: Array[Vector2] = []
	for index: int in spine.size():
		var along := (spine[mini(index + 1, spine.size() - 1)] - spine[maxi(index - 1, 0)]).normalized()
		var crest := 1.5 if index % 2 == 1 else 0.85
		outer.append(spine[index] - along.orthogonal() * -halves[index] * crest)
		inner.append(spine[index] + along.orthogonal() * -halves[index])
	inner.reverse()
	return outer + inner


## A small curled cloud.
static func cloud(on: SideCostumePainter, cloth: SideClothChart, at: Vector2, tone: Color) -> void:
	const EDGE_ON: float = 0.3
	if cloth.get_lead(at) < EDGE_ON:
		return
	var spot := cloth.at(at)
	for puff: Vector3 in [Vector3(-1.5, 0.2, 1.0), Vector3(0.0, -0.6, 1.3), Vector3(1.5, 0.2, 1.0)]:
		on.brush.fill(SideBrush.dot(spot + Vector2(puff.x, puff.y) * on.unit, puff.z * on.unit, 8), tone)
	on.brush.trim(PackedVector2Array([spot + Vector2(-2.4, 1.2) * on.unit, spot + Vector2(2.8, 1.2) * on.unit]), tone, 0.8 * on.unit)


## Close round the neck: white linen, then a bordered band.
static func round_collar(on: SideCostumePainter, cloth: SideClothChart, tone: Color) -> void:
	var ring := on.make_ring()
	if ring != null:
		on.off_cloth(cloth, func() -> void:
			ring.paint_behind(SideTrims.WHITE.lerp(SideBrush.INK, 0.25), 1.7)
			ring.paint_neck()
			ring.paint_band(3.0, 357.0, -1.0, 1.7, SideTrims.WHITE)
			for span: Vector2 in ring.get_spans(-180.0, 180.0):
				ring.paint_ribbon(ring.get_line(span, -1.5, 1.36), 2.2, tone)
				on.brush.trim(ring.get_line(span, -2.8, 1.5), _GOLD, 0.6))
		return
	on.field(cloth, [Vector2(-0.14, -70.0), Vector2(0.0, -70.0), Vector2(0.09, 0.0), Vector2(0.0, 70.0), Vector2(-0.14, 70.0)], SideTrims.WHITE)
	on.border(cloth, [Vector2(-0.01, -180.0), Vector2(0.0, -90.0), Vector2(0.09, 0.0), Vector2(0.0, 90.0), Vector2(-0.01, 180.0)], tone, 2.6)
	on.line(cloth, [Vector2(0.03, -180.0), Vector2(0.04, -90.0), Vector2(0.14, 0.0), Vector2(0.04, 90.0), Vector2(0.03, 180.0)], _GOLD, 0.8)


## A stiff belt of jade plaques set in gold.
static func jade_belt(on: SideCostumePainter, cloth: SideClothChart, from: float, to: float) -> void:
	const PLAQUES: int = 8
	const HALF: float = 12.0
	on.band(cloth, from, to, _RED, true)
	var rim := (to - from) * 0.2
	for index: int in PLAQUES:
		var turn := 360.0 * index / PLAQUES
		if cloth.get_lead(Vector2(from, turn)) < 0.1:
			continue
		on.field(cloth, _get_square(from + rim * 0.4, to - rim * 0.4, turn, HALF), _GOLD)
		on.field(cloth, _get_square(from + rim * 1.4, to - rim * 1.4, turn, HALF * 0.6), _JADE)


static func _get_square(from: float, to: float, turn: float, half: float) -> Array[Vector2]:
	return [Vector2(from, turn - half), Vector2(from, turn + half), Vector2(to, turn + half), Vector2(to, turn - half)]


## The sea round the hem: scales of waves with foam under a golden line.
static func sea(on: SideCostumePainter, cloth: SideClothChart, from: float) -> void:
	const WAVES: int = 10
	const TALL: float = 0.1
	var step := 360.0 / WAVES
	on.band(cloth, from + TALL * 0.6, 1.2, _NAVY)
	for row: int in 2:
		for index: int in WAVES:
			var turn := step * (index + 0.5 * row)
			var foot := from + TALL * (1.0 + row * 0.8)
			for ring: Array in [[1.0, _GOLD], [0.84, _NAVY], [0.66, _TEAL], [0.34, _FOAM]]:
				on.field(cloth, _get_scale(foot, turn, TALL * ring[0], step * 0.5 * ring[0]), ring[1])
	on.band(cloth, 0.93, 1.2, _GOLD)
	on.band(cloth, 0.955, 1.2, _NAVY)


static func _get_scale(foot: float, turn: float, tall: float, half: float) -> Array[Vector2]:
	const STEPS: int = 6
	var out: Array[Vector2] = []
	for step: int in STEPS + 1:
		var angle := PI * step / STEPS
		out.append(Vector2(foot - tall * sin(angle), turn - half * cos(angle)))
	return out
