class_name SideChildDress
extends SideDress
## What children wear: a coat or a short shirt with a sash over loose
## trousers. Everything is drawn for small bones, a grown body does not fit.

const LINE: float = 2.7
const _GROUND_SHIFT := Vector2(0.75, 2.4)
const _HEM_SHADOW: float = 0.6


func _paint_side() -> void:
	var s := _s
	s.paint_far_arm(_brush, _paint_far_arm)
	SideChildHair.paint_ribbon(_brush, s, SideStrands.RIBBON_B)
	SideChildHair.paint(_brush, s)
	var trunk := SideChildTrunk.new(_brush, s)
	for leg: SideChildLeg in [SideChildLeg.new(_brush, s, s.far, 1.0), SideChildLeg.new(_brush, s, s.near, 0.0)]:
		leg.paint()
		_shade_under_hem(leg, trunk)
	trunk.paint_skirt()
	trunk.paint_torso()
	trunk.paint_collar()
	trunk.paint_costume()
	trunk.paint_sash()
	SideHeads.paint(_brush, s)
	SideChildHair.paint_ribbon(_brush, s, SideStrands.RIBBON_A)
	SideChildFace.paint_falling_tears(_brush, s)
	# A book comes before the head.
	SideProps.paint_middle(_brush, s)
	if s.depth[SideRig.WR + s.far] > 0.0 and s.frame.held == null:
		# Folded arms: the far one reaches round before the body.
		s.paint_far_arm(_brush, _paint_far_arm.bind(true))
	SideChildArm.new(_brush, s, s.near, false).paint_side(trunk.torso)


func _paint_far_arm(is_before: bool = false) -> void:
	SideChildArm.new(_brush, _s, _s.far, true).paint_side(PackedVector2Array(), is_before)


func _paint_full() -> void:
	var s := _s
	var arms: Array[SideChildArm] = [SideChildArm.new(_brush, s, SideRig.NEAR, false), SideChildArm.new(_brush, s, SideRig.FAR, false)]
	for arm: SideChildArm in arms:
		if arm.is_behind():
			arm.paint_fore()
	if s.is_front:
		SideChildHair.paint_ribbon(_brush, s, SideStrands.RIBBON_B)
		SideChildHair.paint(_brush, s)
		SideChildHair.paint_ribbon(_brush, s, SideStrands.RIBBON_A)
	SideHeads.paint_nape(_brush, s)
	var trunk := SideChildTrunk.new(_brush, s)
	var lap := SideLap.of(_brush, s)
	if lap == null:
		_paint_legs(trunk)
		trunk.paint_skirt()
	else:
		lap.paint(SideLap.Place.BEHIND)
	trunk.paint_torso_with(arms)
	trunk.paint_collar()
	trunk.paint_costume(lap == null)
	if lap != null:
		lap.paint(SideLap.Place.UNDER_SASH)
	if lap == null or not lap.hides_sash():
		trunk.paint_sash()
	if lap != null:
		lap.paint(SideLap.Place.OVER_SASH)
	if s.is_back:
		_paint_arms_ahead(arms)
		SideChildHair.paint(_brush, s)
		SideHeads.paint(_brush, s)
		SideChildHair.paint_ribbon(_brush, s, SideStrands.RIBBON_B)
		SideChildHair.paint_ribbon(_brush, s, SideStrands.RIBBON_A)
		return
	SideHeads.paint(_brush, s)
	SideProps.paint_before_arms(_brush, s)
	_paint_arms_ahead(arms)


func _paint_arms_ahead(arms: Array[SideChildArm]) -> void:
	for index: int in [1, 0]:
		if not arms[index].is_behind():
			arms[index].paint_fore()
			arms[index].fill_elbow()


# The leg behind first, then the trousers are joined at the top.
func _paint_legs(trunk: SideChildTrunk) -> void:
	const EVEN: float = 1.0
	var gap := _s.depth[SideRig.AN] - _s.depth[SideRig.AN_B]
	var behind := SideRig.FAR if gap > EVEN else SideRig.NEAR
	var first := SideChildLeg.new(_brush, _s, behind, clampf((absf(gap) - 2.0) / 14.0, 0.0, 0.8))
	var last := SideChildLeg.new(_brush, _s, SideRig.FAR - behind, 0.0)
	first.paint()
	_shade_under_hem(first, trunk)
	last.paint()
	_join_trousers(first, last)
	_shade_under_hem(last, trunk)


func _shade_under_hem(leg: SideChildLeg, trunk: SideChildTrunk) -> void:
	for piece: PackedVector2Array in leg.cloth:
		_brush.cast([piece], [trunk.skirt], _GROUND_SHIFT, _HEM_SHADOW)


# No line at the crotch: it begins thin and pale where the legs part.
func _join_trousers(first: SideChildLeg, last: SideChildLeg) -> void:
	const PARTED: float = 1.6
	var right := first if first.hip.x > last.hip.x else last
	var left := last if right == first else first
	var top := minf(first.hip.y, last.hip.y) - 1.5
	var end := minf(first.knee.y, last.knee.y)
	var y := top + 3.0
	while y < end and _edge(right, y, -1.0) - _edge(left, y, 1.0) < PARTED:
		y += 0.4
	y = top + (y - top) * 0.7
	var solid := clampf((y - top) / (y - top + 1.5) - 0.45, 0.2, 0.9)
	for leg: SideChildLeg in [first, last]:
		var color := _s.colors[SidePalette.PANTS].lerp(_s.colors[SidePalette.PANTS_FAR], leg.deep)
		_brush.canvas.fill_gradient(leg.thigh, Vector2(0.0, top), Vector2(0.0, y + 1.5), [solid, 1.0], [color, Color(color, 0.0)])


static func _edge(leg: SideChildLeg, y: float, side: float) -> float:
	var t := clampf((y - leg.hip.y) / maxf(1.0, leg.knee.y - leg.hip.y), 0.0, 1.0)
	return lerpf(leg.hip.x, leg.knee.x, t) + side * lerpf(SideChildLeg.WIDTHS.x, SideChildLeg.WIDTHS.y, t)
