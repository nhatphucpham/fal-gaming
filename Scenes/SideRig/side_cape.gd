class_name SideCape
extends RefCounted
## A cloak tied before the throat and falling down the back. It hangs on a
## strand of its own (SideStrands.CAPE), behind the body until that turns its
## back to us.
## [codeblock]
## SideCape.paint(brush, subject, SideLoadPainter.Place.BEHIND)
## [/codeblock]

const LINKS: int = 9
## Down to here, of the way from the neck to the ground.
const _LENGTH: float = 0.82
## Shoulders and hem, by how far out the shoulder joint is.
const _WIDTHS := Vector2(1.18, 1.75)


static func get_cord(body: SideBody) -> SideCords.Cord:
	return SideCords.Cord.new(LINKS + 1, (body.thigh + body.shin + body.ankle + body.abdomen + body.chest) * _LENGTH / LINKS, SideRig.NECK)


static func paint(brush: SideBrush, s: SideSubject, place: SideLoadPainter.Place) -> void:
	var worn := SideAccessoryPainter.get_worn(s, SideAccessory.Place.BACK)
	if worn == null or not worn.is_cape or place == SideLoadPainter.Place.MIDDLE:
		return
	if s.is_back != (place == SideLoadPainter.Place.AHEAD):
		if place == SideLoadPainter.Place.AHEAD:
			_paint_cord(brush, s)
		return
	var turned := absf(s.frame.sine)
	var line := _hang(s, turned)
	var out := s.frame.body.wide[SideRig.SH]
	# From the side one sees its edge behind and how deep it lies on the back.
	var get_half := func(t: float, behind: float) -> float: return (0.6 + 0.4 * smoothstep(0.0, 0.1, t)) * lerpf(out * _WIDTHS.x, out * _WIDTHS.y, t) * turned + behind * (1.0 - turned)
	var ahead := func(t: float) -> float: return get_half.call(t, 5.0)
	var behind := func(t: float) -> float: return get_half.call(t, SideAccessoryPainter.get_chest(s) * 0.85 + 6.0 * t)
	var is_flipped := s.frame.face * s.frame.cosine < 0.0
	var cloth := SideBrush.band(line, ahead if is_flipped else behind, behind if is_flipped else ahead)
	_paint_cloth(brush, s, worn.color, cloth)


# Seen from front or back, a bent back leans towards or away from us and not
# aside: the cloth falls straight, with a little of its swing.
static func _hang(s: SideSubject, turned: float) -> PackedVector2Array:
	const SWING_LEFT: float = 0.3
	var line := SideBrush.shifted(s.strands[SideStrands.CAPE], Vector2(0.0, 1.0))
	var tip := s.strands[SideStrands.CAPE][-1]
	for index: int in line.size():
		line[index].x = lerpf(line[index].x, line[0].x + (tip.x - line[0].x) * SWING_LEFT * index / (line.size() - 1.0) * 0.5, turned)
	return line


static func _paint_cloth(brush: SideBrush, s: SideSubject, color: Color, cloth: SideBrush.Band) -> void:
	const FOLDS: Array[float] = [0.2, 0.42, 0.6, 0.82]
	const WAVES: float = 3.5
	const DEEP: float = 1.6
	var hem := PackedVector2Array()
	for step: int in 15:
		var t := step / 14.0
		hem.append(cloth.left[-1].lerp(cloth.right[-1], t) + Vector2(0.0, DEEP * sin(TAU * WAVES * t)))
	var outline := cloth.left.duplicate()
	outline.append_array(hem)
	var up := cloth.right.duplicate()
	up.reverse()
	outline.append_array(up)
	brush.draw(outline, color)
	if s.is_plain:
		return
	var dark := color.lerp(SidePalette.INK, 0.32)
	brush.shade_edge(outline, color.lerp(SidePalette.INK, 0.2), Vector2(3.6, -1.0))
	for share: float in FOLDS:
		var fold := PackedVector2Array()
		for index: int in range(cloth.spine.size() / 4, cloth.spine.size()):
			fold.append(cloth.left[index].lerp(cloth.right[index], share))
		brush.trim(fold, dark, 1.0)


static func _paint_cord(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain or s.is_back:
		return
	var spots := SideSpots.on_body(s, SideRig.NECK, deg_to_rad(s.frame.trunk.lean))
	SideAccessoryPainter.paint_clasp(brush, s, spots)


## From above: the same cloth, bent round the back.
static func paint_above(a: AboveSubject) -> void:
	var worn := SideAccessoryPainter.get_worn(a.s, SideAccessory.Place.BACK)
	var chain := a.s.strands[SideStrands.CAPE]
	if worn == null or chain.size() < 2:
		return
	const STEPS: int = 8
	const DEPTHS := Vector2(5.0, 9.0)
	const WAVE: float = 1.4
	var solid := a.solid
	var out := a.s.frame.body.wide[SideRig.SH]
	var level := Vector3(solid.ahead.x, 0.0, solid.ahead.z).normalized()
	var rows: Array[PackedVector2Array] = []
	var pieces: Array[PackedVector2Array] = []
	for index: int in chain.size():
		var t := float(index) / (chain.size() - 1)
		var half := (0.62 if index == 0 else 1.0) * out * lerpf(_WIDTHS.x, _WIDTHS.y, t)
		var middle := _lay_back(a, chain, t) + level * 2.0
		var row := PackedVector2Array()
		for step: int in STEPS + 1:
			var angle := PI * step / STEPS
			row.append(a.view.project(middle + solid.side * half * cos(angle) - level * lerpf(DEPTHS.x, DEPTHS.y, t) * sin(angle) + Vector3.UP * (WAVE * sin(angle * 5.0) if index == chain.size() - 1 else 0.0)))
		if index > 0:
			pieces.append(AboveView.enclose(rows[-1] + row))
		rows.append(row)
	var cloth := AboveView.join(pieces)
	a.brush.draw(cloth, worn.color)
	if a.s.is_plain:
		return
	a.shade(cloth, worn.color.lerp(SidePalette.INK, 0.22), Vector2(3.0, -2.6))
	if solid.ahead.dot(a.view.out) > 0.3:
		return
	a.brush.canvas.push_clip(cloth)
	for step: int in [2, 4, 6]:
		var fold := PackedVector2Array()
		for row: PackedVector2Array in rows.slice(2):
			fold.append(row[step])
		a.brush.trim(SideBrush.curve(fold), worn.color.lerp(SidePalette.INK, 0.34), 1.0)
	a.brush.canvas.pop_clip(1)


# The middle of the cloth in space: over the back down to the seat, then
# straight to the hem, with the swing its strand has along the way.
static func _lay_back(a: AboveSubject, chain: PackedVector2Array, t: float) -> Vector3:
	const SEAT_AT: float = 0.5
	var solid := a.solid
	var neck := solid.at[SideRig.NECK]
	var seat := solid.at[SideRig.PELVIS]
	var drop := chain[0].distance_to(chain[-1])
	var swing := (chain[-1].x - chain[0].x) * a.s.frame.cosine * 0.5
	if t < SEAT_AT:
		return neck.lerp(seat, t / SEAT_AT)
	var hem := Vector3(seat.x, maxf(2.0, neck.y - drop), seat.z) - Vector3(solid.ahead.x, 0.0, solid.ahead.z).normalized() * clampf(absf(swing), 0.0, 14.0)
	return seat.lerp(hem, (t - SEAT_AT) / (1.0 - SEAT_AT))
