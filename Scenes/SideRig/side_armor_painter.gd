class_name SideArmorPainter
extends RefCounted
## Armour over any coat: rows of small plates on the trunk, from the collar
## to the waist, and three plates over each shoulder. A dress paints the
## chest once its sash is on; the shoulders go over everything.
## [codeblock]
## SideArmorPainter.paint_chest(brush, subject, torso.outline)
## [/codeblock]

const _PLATE := Color("8f9bb0")
const _PLATE_DARK := Color("5f6a84")
const _PLATE_LIGHT := Color("c9d2e0")
const _FAR_ACROSS: float = 30.0
## Shares of the way from the neck to the waist.
const _TOP: float = 0.16
const _BOTTOM: float = 1.12


static func paint_chest(brush: SideBrush, s: SideSubject, outline: PackedVector2Array) -> void:
	if not s.look.has_armor:
		return
	const ROWS: int = 5
	var neck := s.frame.project(s.frame.trunk.neck)
	var waist := s.frame.project(s.frame.trunk.waist)
	var along := (waist - neck).normalized()
	var place := Transform2D(along.orthogonal(), waist - neck, neck)
	# Rows sag in the middle, like the chest they lie round.
	var row := func(height: float) -> PackedVector2Array:
		return place * PackedVector2Array([Vector2(-_FAR_ACROSS, height - 0.1), Vector2(-9.0, height - 0.04), Vector2(0.0, height), Vector2(9.0, height - 0.04), Vector2(_FAR_ACROSS, height - 0.1)])
	var plate: PackedVector2Array = row.call(_TOP)
	var low: PackedVector2Array = row.call(_BOTTOM)
	low.reverse()
	plate.append_array(low)
	brush.canvas.push_clip(outline)
	brush.fill(plate, s.colors[SidePalette.COAT] if s.is_plain else _PLATE)
	if not s.is_plain:
		_paint_rows(brush, s, place, row, ROWS)
	brush.canvas.stroke(outline, true, SideBrush.INK, 0.9)
	brush.canvas.pop_clip(1)


static func _paint_rows(brush: SideBrush, s: SideSubject, place: Transform2D, row: Callable, count: int) -> void:
	var shade := place * PackedVector2Array([Vector2(3.4, _TOP), Vector2(_FAR_ACROSS, _TOP), Vector2(_FAR_ACROSS, _BOTTOM), Vector2(3.0, _BOTTOM)])
	if s.frame.face > 0.0 or s.is_full:
		brush.fill(shade, Color(_PLATE_DARK, 0.55))
	for index: int in range(1, count):
		var height := lerpf(_TOP, _BOTTOM, float(index) / count)
		brush.trim(row.call(height), _PLATE_DARK, 1.1)
	for edge: float in [_TOP, _BOTTOM]:
		brush.trim(row.call(edge), SideBrush.INK, 3.0)
		brush.trim(row.call(edge), s.colors[SidePalette.GOLD], 1.6)


static func paint_shoulders(brush: SideBrush, s: SideSubject) -> void:
	if not s.look.has_armor:
		return
	if s.is_full:
		_paint_shoulder(brush, s, SideRig.FAR)
		_paint_shoulder(brush, s, SideRig.NEAR)
	elif not s.is_back:
		_paint_shoulder(brush, s, s.near)


# The lowest plate first, each over the next.
static func _paint_shoulder(brush: SideBrush, s: SideSubject, side: int) -> void:
	const PLATES: Array[float] = [0.42, 0.22, 0.0]
	const SIDES: int = 14
	const SHORTEST: float = 13.0
	const HALF := Vector2(3.4, 5.6)
	var shoulder := s.joint(SideRig.SH, side)
	# However short a bent arm looks, the plates do not close up.
	var way := s.joint(SideRig.EL, side) - shoulder
	var elbow := shoulder + way.normalized() * maxf(way.length(), SHORTEST)
	var size := 1.25 if s.frame.body.head == SideBody.Head.MAN or s.frame.body.has_belly else 1.0
	var turn := (elbow - shoulder).angle()
	for share: float in PLATES:
		var plate := SideBrush.ellipse(shoulder.lerp(elbow, share), HALF * size, turn, SIDES)
		brush.draw(plate, s.colors[SidePalette.COAT] if s.is_plain else _PLATE)
		if not s.is_plain:
			# The upper edge catches the light.
			brush.trim(SideBrush.ellipse(shoulder.lerp(elbow, share), HALF * size * 0.74, turn, SIDES).slice(4, 11), Color(_PLATE_LIGHT, 0.75), 0.8)
