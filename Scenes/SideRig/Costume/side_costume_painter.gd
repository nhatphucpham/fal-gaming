class_name SideCostumePainter
extends RefCounted
## Draws a costume's details on the plain coat that a body's own dress has
## painted, by the places of a SideClothChart: the same marks serve a slim
## woman and a stout man, seen from any side and from above.
## [codeblock]
## SideCostumePainter.paint(brush, subject, trunk_chart, skirt_chart)
## [/codeblock]

var brush: SideBrush
var s: SideSubject
## The size of a mark on this body, beside the woman's.
var unit: float

var _is_above: bool


func _init(on: SideBrush, subject: SideSubject, is_above: bool) -> void:
	brush = on
	s = subject
	_is_above = is_above
	unit = {SideBody.Head.CHILD: 0.66, SideBody.Head.STOUT: 1.35, SideBody.Head.MAN: 1.3}.get(s.frame.body.head, 1.0)


## `skirt` is null where the coat has none. Without a sash both become one
## cloth.
static func paint(on: SideBrush, subject: SideSubject, trunk: SideClothChart, skirt: SideClothChart = null) -> void:
	var costume := subject.look.costume
	if costume == null:
		return
	var painter := SideCostumePainter.new(on, subject, false)
	if skirt != null and not costume.has_sash:
		painter._join(trunk, skirt)
	if not subject.is_plain:
		painter._draw_on(skirt, costume.skirt)
		painter._draw_on(trunk, costume.trunk)


## One part, seen from above.
static func paint_above(on: SideBrush, subject: SideSubject, cloth: SideClothChart, is_skirt: bool) -> void:
	var costume := subject.look.costume
	if costume == null or subject.is_plain:
		return
	SideCostumePainter.new(on, subject, true)._draw_on(cloth, costume.skirt if is_skirt else costume.trunk)


func _draw_on(cloth: SideClothChart, details: Callable) -> void:
	if cloth == null or not details.is_valid():
		return
	brush.canvas.push_clip(cloth.outline)
	details.call(self, cloth)
	brush.canvas.pop_clip(1)


# Covers the line between both where a sash would.
func _join(trunk: SideClothChart, skirt: SideClothChart) -> void:
	const FROM: float = 0.8
	const TO: float = 0.16
	const LOWEST: float = 0.6
	var inside := SideLine.outline(0.8)
	var top := trunk.get_level(FROM)
	var waist := trunk.get_level(0.97)
	# The end of the trunk hangs a little over the skirt.
	var end := -INF
	for point: Vector2 in trunk.outline:
		end = maxf(end, point.y)
	var to := TO
	while to < LOWEST and skirt.at(Vector2(to, 0.0)).y < end + 2.0:
		to += 0.04
	var low := skirt.get_level(to)
	var left := PackedVector2Array([top[0], waist[0], low[0]])
	var right := PackedVector2Array([top[-1], waist[-1], low[-1]])
	for index: int in 3:
		var inwards := (right[index] - left[index]).normalized() * inside
		left[index] += inwards
		right[index] -= inwards
	left = ShapeCanvas.smooth(left, 8)
	right = ShapeCanvas.smooth(right, 8)
	var shade := left.duplicate()
	for index: int in range(left.size() - 1, -1, -1):
		shade.append(left[index].lerp(right[index], 0.2))
	right.reverse()
	var patch := left + right
	brush.fill(patch, s.colors[SidePalette.COAT])
	if not s.is_plain:
		brush.fill(shade, s.colors[SidePalette.COAT_DARK])


## Where a leading part's collar goes round the neck; the others have theirs on
## the cloth, and so has everyone seen from above. While it is painted the
## cloth's own edge does not cut it: see `off_cloth`.
func make_ring() -> SideNeckRing:
	return SideNeckRing.new(brush, s) if s.is_lead and not _is_above else null


func off_cloth(cloth: SideClothChart, painted: Callable) -> void:
	brush.canvas.pop_clip(1)
	painted.call()
	brush.canvas.push_clip(cloth.outline)


# ---- What details are made of ----

func color(id: int) -> Color:
	return s.colors[id]


func line(cloth: SideClothChart, places: Array[Vector2], tone: Color, width: float) -> void:
	for run: PackedVector2Array in cloth.trace(places):
		if tone == SideBrush.INK:
			brush.seam(run, width * unit)
		else:
			brush.trim(run, tone, width * unit)


## A line with ink on both sides.
func border(cloth: SideClothChart, places: Array[Vector2], tone: Color, width: float) -> void:
	for run: PackedVector2Array in cloth.trace(places):
		brush.line_around(run, width * unit, 1.3)
	line(cloth, places, tone, width)


func field(cloth: SideClothChart, corners: Array[Vector2], tone: Color, is_inked: bool = false) -> void:
	var area := cloth.enclose(corners)
	if area.is_empty():
		return
	brush.fill(area, tone)
	if is_inked:
		area.append(area[0])
		brush.seam(area, 1.0)


## All round, between two heights.
func band(cloth: SideClothChart, from: float, to: float, tone: Color, is_inked: bool = false) -> void:
	brush.fill(cloth.get_band(from, to), tone)
	if is_inked:
		for down: float in [from, to]:
			brush.seam(cloth.get_level(down), 1.0)


## Everything from this height down.
func below(cloth: SideClothChart, down: float, tone: Color) -> void:
	const FAR: float = 40.0
	var edge := cloth.get_level(down)
	var along := (edge[-1] - edge[0]).normalized() * FAR
	edge.insert(0, edge[0] - along)
	edge.append(edge[-1] + along)
	var under := along.orthogonal() * -1.0
	brush.fill(edge + PackedVector2Array([edge[-1] + under, edge[0] + under]), tone)


func level(cloth: SideClothChart, down: float, tone: Color, width: float) -> void:
	brush.trim(cloth.get_level(down), tone, width * unit)


func dot(cloth: SideClothChart, place: Vector2, radius: float, tone: Color, is_inked: bool = true) -> void:
	const EDGE_ON: float = 0.12
	if cloth.get_lead(place) < EDGE_ON:
		return
	var spot := SideBrush.dot(cloth.at(place), radius * unit, 10)
	if is_inked:
		brush.draw(spot, tone, 1.5)
	else:
		brush.fill(spot, tone)


## The dark at the edge away from the light, over what was laid on the cloth.
func shade(cloth: SideClothChart, tone: Color) -> void:
	brush.shade_edge(cloth.outline, tone, Vector2(2.6, -1.8))
