class_name SideTrims
extends RefCounted
## Parts of clothes that several costumes share: collars, buttons, hems,
## badges and patterns. Places are SideClothChart's, down 0..1 and degrees
## round the body.
## [codeblock]
## SideTrims.stand_collar(on, cloth, Color.WHITE)
## [/codeblock]

const WHITE := Color("fbf6ec")
const GOLD := Color("eebb4d")
const BLACK := Color("2a2433")


## A narrow band standing up round the neck, split in front.
static func stand_collar(on: SideCostumePainter, cloth: SideClothChart, tone: Color) -> void:
	on.band(cloth, -0.09, 0.05, tone, true)
	on.line(cloth, [Vector2(-0.09, 0.0), Vector2(0.05, 0.0)], SideBrush.INK, 0.9)


## Fastened from the throat to the armpit and down the side.
static func side_fastening(on: SideCostumePainter, cloth: SideClothChart, tone: Color) -> void:
	on.line(cloth, [Vector2(0.05, 0.0), Vector2(0.17, -26.0), Vector2(0.34, -62.0), Vector2(1.0, -84.0)], on.color(SidePalette.COAT_DARK), 1.2)
	for place: Vector2 in [Vector2(0.09, -8.0), Vector2(0.2, -34.0), Vector2(0.34, -62.0)]:
		on.dot(cloth, place, 0.8, tone, false)


## Down the middle, with `count` buttons.
static func buttons(on: SideCostumePainter, cloth: SideClothChart, tone: Color, count: int, from: float = 0.14, to: float = 0.94) -> void:
	on.line(cloth, [Vector2(0.04, 4.0), Vector2(1.0, 4.0)], on.color(SidePalette.COAT_DARK), 1.0)
	for index: int in count:
		on.dot(cloth, Vector2(lerpf(from, to, index / maxf(count - 1.0, 1.0)), -3.0), 0.75, tone, false)


## Two laps crossed on the chest, bordered, skin or a lining between them.
static func crossed_collar(on: SideCostumePainter, cloth: SideClothChart, tone: Color, width: float = 2.4) -> void:
	on.field(cloth, [Vector2(-0.12, -52.0), Vector2(0.3, 2.0), Vector2(-0.12, 52.0)], SideTrims.WHITE)
	on.field(cloth, [Vector2(-0.14, -36.0), Vector2(0.2, 1.0), Vector2(-0.14, 36.0)], on.color(SidePalette.SKIN))
	on.border(cloth, [Vector2(-0.04, -56.0), Vector2(0.12, -26.0), Vector2(0.3, 4.0)], tone, width)
	on.border(cloth, [Vector2(-0.04, 56.0), Vector2(0.14, 26.0), Vector2(0.32, -4.0), Vector2(0.7, -34.0), Vector2(1.02, -50.0)], tone, width)
	nape(on, cloth, tone, width)


## The collar behind the neck.
static func nape(on: SideCostumePainter, cloth: SideClothChart, tone: Color, width: float) -> void:
	on.border(cloth, [Vector2(-0.04, 56.0), Vector2(0.02, 110.0), Vector2(0.05, 180.0), Vector2(0.02, 250.0), Vector2(-0.04, 304.0)], tone, width)


## Two points of a shirt's collar.
static func shirt_collar(on: SideCostumePainter, cloth: SideClothChart, tone: Color) -> void:
	on.field(cloth, [Vector2(-0.12, -30.0), Vector2(0.09, 0.0), Vector2(-0.12, 30.0)], on.color(SidePalette.SKIN_SHADE))
	on.band(cloth, -0.12, 0.0, tone)
	on.field(cloth, [Vector2(-0.12, -26.0), Vector2(-0.12, 26.0), Vector2(0.1, 0.0)], on.color(SidePalette.SKIN_SHADE))
	for way: float in [-1.0, 1.0]:
		on.field(cloth, [Vector2(-0.1, way * 78.0), Vector2(0.05, way * 74.0), Vector2(0.21, way * 36.0), Vector2(0.09, way * 2.0), Vector2(-0.08, way * 24.0)], tone, true)
	on.line(cloth, [Vector2(0.03, 72.0), Vector2(0.06, 180.0), Vector2(0.03, 288.0)], SideBrush.INK, 0.9)


## What shows between lapels: shirt, and a tie unless it is transparent.
static func lapels(on: SideCostumePainter, cloth: SideClothChart, tone: Color, tie: Color, low: float) -> void:
	on.field(cloth, [Vector2(-0.12, -44.0), Vector2(low, 0.0), Vector2(-0.12, 44.0)], WHITE)
	if tie.a > 0.0:
		on.field(cloth, [Vector2(0.07, -9.0), Vector2(0.07, 9.0), Vector2(0.14, 5.0), Vector2(low * 0.8, 11.0), Vector2(low + 0.06, 0.0), Vector2(low * 0.8, -11.0), Vector2(0.14, -5.0)], tie, true)
	else:
		on.field(cloth, [Vector2(-0.14, -28.0), Vector2(0.12, 0.0), Vector2(-0.14, 28.0)], on.color(SidePalette.SKIN))
	for way: float in [-1.0, 1.0]:
		on.field(cloth, [Vector2(-0.08, way * 48.0), Vector2(0.02, way * 66.0), Vector2(0.19, way * 54.0), Vector2(0.23, way * 62.0), Vector2(low, way * 1.0), Vector2(0.16, way * 26.0)], tone, true)
	on.line(cloth, [Vector2(0.0, 64.0), Vector2(0.05, 180.0), Vector2(0.0, 296.0)], SideBrush.INK, 0.9)


static func round_neck(on: SideCostumePainter, cloth: SideClothChart, tone: Color) -> void:
	on.field(cloth, [Vector2(-0.14, -60.0), Vector2(0.03, -34.0), Vector2(0.09, 0.0), Vector2(0.03, 34.0), Vector2(-0.14, 60.0)], on.color(SidePalette.SKIN_SHADE))
	on.line(cloth, [Vector2(-0.02, -70.0), Vector2(0.05, -34.0), Vector2(0.1, 0.0), Vector2(0.05, 34.0), Vector2(-0.02, 70.0)], tone, 1.7)
	on.line(cloth, [Vector2(-0.02, 70.0), Vector2(0.03, 180.0), Vector2(-0.02, 290.0)], tone, 1.7)


## Bands along the edge of a skirt.
static func hem(on: SideCostumePainter, cloth: SideClothChart, tone: Color, tall: float = 0.06, line_tone: Color = Color.TRANSPARENT) -> void:
	on.band(cloth, 1.0 - tall, 1.2, tone)
	if line_tone.a > 0.0:
		on.level(cloth, 1.0 - tall - 0.03, line_tone, 0.9)


## Open at both sides from the waist, white trousers in the gap.
static func side_slits(on: SideCostumePainter, cloth: SideClothChart, from: float) -> void:
	for middle: float in [90.0, -90.0]:
		on.field(cloth, [Vector2(from, middle), Vector2(1.2, middle - 15.0), Vector2(1.2, middle + 15.0)], on.color(SidePalette.PANTS_DARK))
		on.line(cloth, [Vector2(from, middle), Vector2(1.1, middle - 14.0)], SideBrush.INK, 0.9)
		on.line(cloth, [Vector2(from, middle), Vector2(1.1, middle + 14.0)], SideBrush.INK, 0.9)


static func pleats(on: SideCostumePainter, cloth: SideClothChart, every: float, from: float = 0.08) -> void:
	var turn := -180.0 + every / 2.0
	while turn < 180.0:
		on.line(cloth, [Vector2(from, turn), Vector2(0.96, turn)], on.color(SidePalette.COAT_DARK), 0.9)
		turn += every


## Small blossoms strewn over the cloth, the same ones in every view.
static func blossoms(on: SideCostumePainter, cloth: SideClothChart, tone: Color, heart: Color, rows: int, from: float = 0.1) -> void:
	for row: int in rows:
		for index: int in 6:
			var place := Vector2(lerpf(from, 0.86, (row + 0.5) / rows), index * 60.0 + (row % 2) * 30.0 + 12.0)
			if cloth.get_lead(place) < 0.25:
				continue
			on.brush.fill(SideBrush.blossom(cloth.at(place), 1.75 * on.unit), tone)
			on.brush.fill(SideBrush.dot(cloth.at(place), 0.55 * on.unit, 8), heart)


## A square badge of rank on chest and back.
static func rank_badge(on: SideCostumePainter, cloth: SideClothChart, ground: Color, thread: Color) -> void:
	for middle: float in [0.0, 180.0]:
		on.field(cloth, [Vector2(0.28, middle - 38.0), Vector2(0.28, middle + 38.0), Vector2(0.66, middle + 38.0), Vector2(0.66, middle - 38.0)], ground, true)
		on.line(cloth, [Vector2(0.33, middle - 30.0), Vector2(0.33, middle + 30.0)], thread, 0.8)
		on.line(cloth, [Vector2(0.61, middle - 30.0), Vector2(0.55, middle - 12.0), Vector2(0.61, middle), Vector2(0.55, middle + 12.0), Vector2(0.61, middle + 30.0)], thread, 1.0)
		on.line(cloth, [Vector2(0.44, middle - 20.0), Vector2(0.5, middle), Vector2(0.4, middle + 20.0)], thread, 1.4)
		on.dot(cloth, Vector2(0.42, middle + 4.0), 1.0, thread, false)


## A coiled dragon in a round: body, crest and a red pearl.
static func dragon_round(on: SideCostumePainter, cloth: SideClothChart, down: float, middle: float, size: float, thread: Color) -> void:
	const TURNS: int = 14
	if cloth.get_lead(Vector2(down, middle)) < 0.2:
		return
	var at := func(angle: float, radius: float) -> Vector2: return Vector2(down + sin(angle) * radius * size * 0.0125, middle + cos(angle) * radius * size)
	var ring: Array[Vector2] = []
	var coil: Array[Vector2] = []
	for step: int in TURNS + 1:
		var share := float(step) / TURNS
		ring.append(at.call(TAU * share, 1.0))
		coil.append(at.call(0.6 + 5.2 * share, 0.74 - 0.5 * share + 0.07 * sin(share * 22.0)))
	on.line(cloth, ring, thread, 0.9)
	on.line(cloth, coil, thread, 1.7)
	on.dot(cloth, at.call(0.6, 0.66), 0.9, thread, false)
	on.dot(cloth, Vector2(down, middle), 0.8, Color("d8402f"), false)


## Rolling waves over a hem.
static func waves(on: SideCostumePainter, cloth: SideClothChart, down: float, tones: Array[Color]) -> void:
	for index: int in tones.size():
		var line: Array[Vector2] = []
		for step: int in 25:
			line.append(Vector2(down + index * 0.045 + 0.022 * sin(step * PI / 2.0 + index), -180.0 + step * 15.0))
		on.line(cloth, line, tones[index], 1.5)


static func pocket(on: SideCostumePainter, cloth: SideClothChart, from: Vector2, to: Vector2, tone: Color) -> void:
	on.line(cloth, [from, Vector2(to.x, from.y), to, Vector2(from.x, to.y), from], tone, 0.8)


## Of a hood lying on the back.
static func hood(on: SideCostumePainter, cloth: SideClothChart, tone: Color, dark: Color) -> void:
	on.field(cloth, [Vector2(-0.12, 74.0), Vector2(0.08, 100.0), Vector2(0.26, 140.0), Vector2(0.34, 180.0), Vector2(0.26, 220.0), Vector2(0.08, 260.0), Vector2(-0.12, 286.0)], tone, true)
	on.line(cloth, [Vector2(0.0, 110.0), Vector2(0.12, 145.0), Vector2(0.16, 180.0), Vector2(0.12, 215.0), Vector2(0.0, 250.0)], dark, 1.4)
	for way: float in [-1.0, 1.0]:
		on.field(cloth, [Vector2(-0.12, way * 80.0), Vector2(0.06, way * 66.0), Vector2(0.17, way * 2.0), Vector2(0.04, way * 8.0), Vector2(-0.12, way * 34.0)], tone, true)
		on.line(cloth, [Vector2(0.14, way * 13.0), Vector2(0.36, way * 14.0)], SideTrims.WHITE, 0.9)
