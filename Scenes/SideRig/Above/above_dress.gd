class_name AboveDress
extends RefCounted
## Body and clothes seen from above: legs, a skirt between rings at waist and
## hem, the trunk, sleeves. An outfit is a row in `CUTS`; its colours are the
## palette's.
## [codeblock]
## var dress := AboveDress.new(subject)
## dress.paint_trunk()
## [/codeblock]

enum Feet { BOOTS, SHOES, SANDALS, BARE, WRAPPED }
enum Cuff { PLAIN, BRACER, WIDE, WRAPPED }

## `hem`: how far down the leg the coat goes, 0 the hips to 1 the ankle;
## `sleeve`: how far down the arm, 1 the wrist; `trousers`: how far down the
## leg they go; `edge`: colour of the hem's border; `is_crossed`: one side of
## the coat laps over the other; `is_torn`: ragged and patched.
const _USUAL: Dictionary = {"hem": 0.0, "sleeve": 1.0, "trousers": 1.0, "feet": Feet.SHOES, "cuff": Cuff.PLAIN, "edge": SidePalette.GOLD, "is_crossed": true, "is_torn": false, "has_sash": true}
const CUTS: Dictionary[SideLook.Outfit, Dictionary] = {
	SideLook.Outfit.ROBE: {"hem": 0.74, "feet": Feet.BOOTS, "cuff": Cuff.BRACER},
	SideLook.Outfit.MODERN: {"has_sash": false, "is_crossed": false},
	SideLook.Outfit.BARE_CHEST: {"sleeve": 0.0, "trousers": 0.62, "feet": Feet.WRAPPED, "cuff": Cuff.WRAPPED, "is_crossed": false},
	SideLook.Outfit.WRAP: {"sleeve": 0.5, "trousers": 0.62, "feet": Feet.WRAPPED, "cuff": Cuff.WRAPPED},
	SideLook.Outfit.GOWN: {"hem": 0.94, "cuff": Cuff.WIDE, "edge": SidePalette.SASH},
	SideLook.Outfit.TUNIC: {"hem": 0.5, "feet": Feet.BOOTS, "cuff": Cuff.BRACER},
	SideLook.Outfit.CHILD_COAT: {"hem": 0.5},
	SideLook.Outfit.CHILD_SHIRT: {"hem": 0.16, "sleeve": 0.6, "trousers": 0.86, "feet": Feet.BARE},
	SideLook.Outfit.APRON: {"hem": 0.24, "sleeve": 0.8},
	SideLook.Outfit.PLAIN_COAT: {"hem": 0.24},
	SideLook.Outfit.SILK: {"hem": 0.26},
	SideLook.Outfit.KASAYA: {"hem": 0.3, "edge": SidePalette.WRAP, "has_sash": false},
	SideLook.Outfit.RAGS: {"hem": 0.16, "sleeve": 0.62, "trousers": 0.88, "feet": Feet.SANDALS, "edge": SidePalette.COAT_DARK, "is_torn": true},
	SideLook.Outfit.HOMESPUN: {"hem": 0.18, "feet": Feet.SANDALS, "edge": SidePalette.COAT_DARK},
	SideLook.Outfit.ELDER_COAT: {"hem": 0.42, "edge": SidePalette.TRIM},
	SideLook.Outfit.ELDER_LONG_COAT: {"hem": 0.76, "edge": SidePalette.TRIM},
}
const _LINE: float = SideBrush.LINE * 2.0
## The skirt stands this far off the leg.
const _LOOSE: float = 2.6

## No trousers show beside the skirt, as when it is sat on.
var has_coat_on_thighs: bool = false

var _a: AboveSubject
var _cut: Dictionary
var _costume: SideCostume
var _is_skirted: bool
var _hips: PackedVector3Array
var _waist: PackedVector3Array
## Between the waist and the shoulders: its middle.
var _chest_at: Vector3
var _shoulders_at: Vector3
## Of the trunk, as it is seen.
var _outline: PackedVector2Array


func _init(subject: AboveSubject) -> void:
	_a = subject
	_cut = _USUAL.merged(CUTS.get(_a.s.look.outfit, {}), true)
	_costume = _a.s.look.costume
	if _costume != null:
		_cut.merge(_costume.get_above_cut(), true)
		_cut.hem = _costume.get_above_hem(_cut.hem)
	_is_skirted = _cut.hem > 0.0
	var solid := _a.solid
	var shape := _a.shape
	_hips = _get_ring(solid.at[SideRig.PELVIS] - solid.up * 1.0, shape.hip, shape.belly * 0.8)
	_waist = _get_ring(solid.at[SideRig.WAIST].lerp(solid.at[SideRig.PELVIS], 0.25), shape.waist, shape.belly)
	_shoulders_at = solid.at[SideRig.SH].lerp(solid.at[SideRig.SH_B], 0.5)
	_chest_at = solid.at[SideRig.WAIST].lerp(_shoulders_at, 0.62)


func get_legs_depth(side: int) -> float:
	const UNDER: float = 0.5
	var own := _a.get_depth(SideRig.KN, side) - 6.0
	return minf(own, get_skirt_depth() - UNDER) if _covers_knees() else own


func _covers_knees() -> bool:
	return _cut.hem > 0.4


func get_skirt_depth() -> float:
	return _a.view.get_depth(_a.solid.at[SideRig.PELVIS]) - 3.0


func get_trunk_depth() -> float:
	return _a.view.get_depth(_chest_at)


func get_arm_depth(side: int) -> float:
	return _a.get_depth(SideRig.SH, side) * 0.3 + _a.get_depth(SideRig.EL, side) * 0.4 + _a.get_depth(SideRig.WR, side) * 0.3


## Its middle goes `ahead` of the spine.
func _get_ring(at: Vector3, half: Vector2, ahead: float = 0.0) -> PackedVector3Array:
	var solid := _a.solid
	return AboveView.ring(at + solid.ahead * ahead, solid.side * half.x, solid.ahead * half.y)


# Of the way from hip to ankle.
func _on_leg(side: int, share: float) -> Vector3:
	var knee := _a.joint(SideRig.KN, side)
	if share < 0.5:
		return _a.joint(SideRig.HIP, side).lerp(knee, share * 2.0)
	return knee.lerp(_a.joint(SideRig.AN, side), share * 2.0 - 1.0)


## Its coat goes down over the thighs.
func is_skirted() -> bool:
	return _is_skirted


## `is_foot_last`: the shin stands behind its foot, seen from the front.
func paint_leg(side: int, is_foot_last: bool = false) -> void:
	var a := _a
	var view := a.view
	var radii := a.shape.leg
	var is_far := side == a.s.far
	var pants := a.color(SidePalette.PANTS_FAR if is_far and not a.s.is_plain else SidePalette.PANTS)
	var hip := a.joint(SideRig.HIP, side)
	var knee := a.joint(SideRig.KN, side)
	var ankle := a.joint(SideRig.AN, side)
	is_foot_last = is_foot_last or is_sole_seen(side)
	if not is_foot_last:
		_paint_foot(side, is_far)
	var end: float = _cut.trousers
	var low := knee.lerp(ankle, end * 2.0 - 1.0) if end > 0.5 else knee
	var feet: Feet = _cut.feet
	if feet == Feet.BOOTS:
		a.brush.add(view.limb(knee.lerp(ankle, 0.1), ankle, radii.y * 0.95, radii.z * 1.1), a.color(SidePalette.BOOT))
		low = knee.lerp(ankle, 0.2)
	elif end < 1.0:
		a.brush.add(view.limb(knee, ankle, radii.y * 0.8, radii.z * 0.9), a.color(SidePalette.SKIN))
		if feet == Feet.WRAPPED:
			a.brush.add(view.limb(knee.lerp(ankle, 0.66), ankle, radii.z * 1.05, radii.z), a.color(SidePalette.WRAP))
	a.brush.flush(_LINE)
	var wide := 1.35 if feet == Feet.WRAPPED else 1.0
	a.brush.add(view.limb(hip, knee, radii.x, radii.y * wide), a.color(SidePalette.COAT) if has_coat_on_thighs else pants)
	a.brush.add(view.limb(knee, low, radii.y * wide, lerpf(radii.y, radii.z * 1.15, end) * wide), pants)
	a.brush.shade_under(view.project(knee), view.project(low), radii.y, a.color(SidePalette.PANTS_DARK), 1.0)
	a.brush.flush(_LINE)
	if is_foot_last:
		_paint_foot(side, is_far)


## Lying down, the soles are what is nearest to us.
func is_sole_seen(side: int) -> bool:
	const TURNED: float = 0.45
	return _get_sole_way(side).dot(_a.view.out) > TURNED


# Out of the sole: away from the ankle, across the foot.
func _get_sole_way(side: int) -> Vector3:
	var heel := _a.joint(SideRig.SOLE, side)
	var along := (_a.joint(SideRig.TOE, side) - heel).normalized()
	var leg := heel - _a.joint(SideRig.AN, side)
	return (leg - along * leg.dot(along)).normalized()


# A foot from below: wide at the ball, a paler sole inside its edge.
func _paint_sole(side: int, heel: Vector3, toe: Vector3, tone: Color) -> void:
	const EDGE: float = 0.72
	var a := _a
	var radius := a.shape.leg.z
	a.brush.draw(a.view.limb(heel, toe, radius * 1.05, radius * 1.4), tone)
	if a.s.is_plain:
		return
	var inner := a.color(SidePalette.SKIN) if _cut.feet == Feet.BARE else tone.lerp(a.color(SidePalette.SOLE), 0.4)
	a.brush.fill(a.view.limb(heel.lerp(toe, 0.04), heel.lerp(toe, 0.96), radius * 1.05 * EDGE, radius * 1.4 * EDGE), inner)


## Over a hem that reaches down to it.
func paint_seen_sole(side: int) -> void:
	_paint_foot(side, side == _a.s.far)


func _paint_foot(side: int, is_far: bool) -> void:
	var a := _a
	var radius := a.shape.leg.z
	var heel := a.joint(SideRig.SOLE, side) + Vector3.UP * radius * 0.7
	var ankle := a.joint(SideRig.AN, side)
	var toe := a.joint(SideRig.TOE, side)
	# Toes point a little outwards.
	toe += a.solid.side * (1.6 if side == SideRig.NEAR else -1.6)
	var tone := SidePalette.SHOE_FAR if is_far else SidePalette.SHOE
	match _cut.feet:
		Feet.BOOTS:
			tone = SidePalette.BOOT_FAR if is_far else SidePalette.BOOT
		Feet.WRAPPED:
			tone = SidePalette.BOOT
		Feet.BARE, Feet.SANDALS:
			tone = SidePalette.SKIN_FAR if is_far else SidePalette.SKIN
	if _a.s.frame.body.has_belly:
		tone = SidePalette.BOOT
	if is_sole_seen(side):
		_paint_sole(side, heel, toe, a.color(tone))
		return
	a.brush.draw(a.view.limb(heel, toe, radius * 0.95, radius * 1.05), a.color(tone))
	if _cut.feet == Feet.SANDALS:
		for share: float in [0.45, 0.8]:
			a.brush.trim(SideBrush.across(a.view.project(ankle.lerp(toe, share)), a.view.project(ankle), a.view.project(toe), radius), a.color(SidePalette.SASH), 1.3)


## The part of the coat below the sash: from the waist round the hips to a
## hem that goes with both legs.
func paint_skirt() -> void:
	var a := _a
	var shape := a.shape
	var coat := a.color(SidePalette.COAT)
	if not _is_skirted:
		_paint_seat()
		return
	var hem := PackedVector3Array()
	var down: float = _cut.hem
	var flare := 1.0 + 0.35 * a.s.v[SidePose.FLARE]
	for side: int in 2:
		var at := _on_leg(side, down)
		var wide := lerpf(shape.hip.y * 0.8, shape.leg.y + _LOOSE, minf(1.0, down * 1.3)) * flare
		var half := Vector2(wide * 0.9, wide)
		hem.append_array(AboveView.ring(at + a.solid.side * (0.8 if side == SideRig.NEAR else -0.8), Vector3(0.0, 0.0, half.x), Vector3(half.y, 0.0, 0.0), 12))
	if a.shape.belly > 0.0:
		hem.append_array(_get_ring(a.solid.at[SideRig.PELVIS].lerp(_on_leg(0, down).lerp(_on_leg(1, down), 0.5), 0.8), shape.hip, shape.belly * 0.8))
	var knees := PackedVector3Array()
	# A hem below the knees is held out by them when they bend.
	if down > 0.6:
		for side: int in 2:
			knees.append_array(AboveView.ring(a.joint(SideRig.KN, side), Vector3(shape.leg.x + _LOOSE * 0.6, 0.0, 0.0), Vector3(0.0, 0.0, shape.leg.x + _LOOSE * 0.6), 12))
			knees.append(a.joint(SideRig.KN, side) + Vector3.UP * shape.leg.y)
	var low := a.view.project_all(hem)
	var bent := a.view.project_all(knees)
	var hem_hull := AboveView.enclose(low)
	var hips := a.view.project_all(_hips)
	var outline := AboveView.join([AboveView.enclose(a.view.project_all(_waist) + hips), AboveView.enclose(hips + bent), AboveView.enclose((bent if not bent.is_empty() else hips) + low)])
	a.brush.draw(outline, coat)
	if a.s.is_plain:
		return
	var edge := _find_edge(outline, hem_hull)
	a.brush.canvas.push_clip(outline)
	_paint_folds(edge)
	a.shade(outline, a.color(SidePalette.COAT_DARK), Vector2(4.0, -2.0))
	if _costume != null:
		SideCostumePainter.paint_above(a.brush, a.s, _get_skirt_chart(outline), true)
	elif edge.size() > 1:
		var middle := a.view.project(a.solid.at[SideRig.PELVIS])
		a.brush.trim(_pull(edge, middle, 1.9), a.color(_cut.edge), 1.7)
		if _cut.edge == SidePalette.GOLD:
			a.brush.trim(_pull(edge, middle, 3.5), a.color(SidePalette.COAT_DARK), 0.8)
	if a.s.look.outfit == SideLook.Outfit.APRON and (a.s.v[SidePose.HY] > SideLap.LOW or a.solid.ahead.dot(a.view.out) > 0.0 or not a.s.is_full):
		_paint_apron(low)
	a.brush.canvas.pop_clip(1)


# Its hem goes round both legs.
func _get_skirt_chart(outline: PackedVector2Array) -> SideClothChart:
	var solid := _a.solid
	var shape := _a.shape
	var legs: Array[Vector3] = [_on_leg(0, _cut.hem), _on_leg(1, _cut.hem)]
	var apart := legs[0] - legs[1]
	var wide := lerpf(shape.hip.y * 0.8, shape.leg.y + _LOOSE, minf(1.0, _cut.hem * 1.3))
	var half := Vector2(absf(apart.dot(solid.side)) / 2.0 + wide, absf(apart.dot(solid.ahead)) / 2.0 + wide)
	var top := solid.at[SideRig.PELVIS] + solid.ahead * shape.belly * 0.8
	var rings: Array[Array] = []
	for share: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var size := shape.hip.lerp(half, share)
		rings.append([top.lerp(legs[0].lerp(legs[1], 0.5), share), solid.side * size.x, solid.ahead * size.y])
	return SideClothChart.on_rings(_a.view, outline, rings)


# From the end of the neck to the sash, or to the hips without one.
func _get_trunk_chart(outline: PackedVector2Array) -> SideClothChart:
	var solid := _a.solid
	var shape := _a.shape
	var neck := Vector2.ONE * (shape.neck + 0.8)
	var rings: Array[Array] = [
		[solid.at[SideRig.NECK] - solid.up, neck], [_shoulders_at + solid.up * 0.8, Vector2(shape.shoulder.x * 0.8, shape.shoulder.y)],
		[_chest_at + solid.ahead * (shape.bust + shape.belly * 0.4), shape.chest],
		[_chest_at.lerp(solid.at[SideRig.WAIST], 0.5) + solid.ahead * (shape.bust * 0.5 + shape.belly * 0.7), shape.chest.lerp(shape.waist, 0.5)],
		[solid.at[SideRig.WAIST].lerp(solid.at[SideRig.PELVIS], 0.25) + solid.ahead * shape.belly, shape.waist],
	]
	for ring: Array in rings:
		var half: Vector2 = ring[1]
		ring[1] = solid.side * half.x
		ring.append(solid.ahead * half.y)
	return SideClothChart.on_rings(_a.view, outline, rings)


# Trousers over the hips.
func _paint_seat() -> void:
	var a := _a
	var tone := SidePalette.PANTS
	a.brush.add(AboveView.enclose(a.view.project_all(_waist) + a.view.project_all(_hips)), a.color(tone))
	for side: int in 2:
		var hip := a.joint(SideRig.HIP, side)
		a.brush.add(a.view.limb(hip, hip.lerp(a.joint(SideRig.KN, side), 0.5), a.shape.leg.x, a.shape.leg.x * 0.95), a.color(tone))
	a.brush.flush(_LINE)


# The hem's points on the outline are its near edge, from left to right.
static func _find_edge(outline: PackedVector2Array, hem: PackedVector2Array) -> PackedVector2Array:
	const SAME: float = 0.01
	var is_hem := PackedByteArray()
	for point: Vector2 in outline:
		var found := false
		for other: Vector2 in hem:
			found = found or point.distance_squared_to(other) < SAME
		is_hem.append(int(found))
	var start := -1
	for index: int in outline.size():
		if is_hem[index] and not is_hem[index - 1]:
			start = index
	var edge := PackedVector2Array()
	if start < 0:
		return edge
	for step: int in outline.size():
		var index := (start + step) % outline.size()
		if not is_hem[index]:
			break
		edge.append(outline[index])
	return edge


static func _pull(line: PackedVector2Array, to: Vector2, by: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for point: Vector2 in line:
		out.append(point.move_toward(to, by))
	return out


func _paint_folds(edge: PackedVector2Array) -> void:
	const SHARES: Array[float] = [0.24, 0.45, 0.62, 0.8]
	if edge.size() < 4:
		return
	var a := _a
	var hips := a.view.project_all(_hips)
	var center := a.view.project(a.solid.at[SideRig.PELVIS])
	for index: int in SHARES.size():
		var end := edge[int(SHARES[index] * (edge.size() - 1))]
		var from := center.lerp(end, 0.25 + 0.12 * (index % 2))
		var bend := (end - from).orthogonal() * (0.06 if index % 2 == 0 else -0.05)
		var tone := a.color(SidePalette.COAT_DARK) if index != 2 else a.color(SidePalette.COAT).lerp(Color.WHITE, 0.25)
		a.brush.trim(ShapeCanvas.smooth(PackedVector2Array([from, from.lerp(end, 0.55) + bend, end]), 5), tone, 1.1)
	# Where one side of the coat laps over the other, ahead.
	if _cut.is_crossed and a.solid.ahead.dot(a.view.out) > -0.4:
		var front := hips[5]
		a.brush.trim(PackedVector2Array([front, front.lerp(edge[-1] if edge[-1].x > edge[0].x else edge[0], 0.96)]), a.color(SidePalette.COAT_DARK), 1.2)


func _paint_apron(low: PackedVector2Array) -> void:
	var a := _a
	var front := a.solid.ahead * a.shape.hip.y
	var from := a.solid.at[SideRig.WAIST] + a.solid.ahead * (a.shape.belly + a.shape.waist.y)
	var points := PackedVector2Array()
	for aside: float in [-0.75, 0.75]:
		points.append(a.view.project(from + a.solid.side * a.shape.waist.x * aside))
	for aside: float in [0.8, -0.8]:
		points.append(a.view.project(_on_leg(0, _cut.hem).lerp(_on_leg(1, _cut.hem), 0.5) + front * 1.8 + a.solid.side * a.shape.hip.x * aside))
	a.brush.draw(points, a.color(SidePalette.WRAP))


func _get_chest() -> PackedVector3Array:
	return _get_ring(_chest_at, _a.shape.chest, _a.shape.bust + _a.shape.belly * 0.4)


func _get_collar() -> PackedVector3Array:
	return _get_ring(_a.solid.at[SideRig.NECK] - _a.solid.up, Vector2.ONE * (_a.shape.neck + 0.8))


func _get_outline() -> PackedVector2Array:
	if _outline.is_empty():
		var shoulder := _a.shape.shoulder
		_outline = _a.view.loft([_get_belt(2.2, 0.0) if _cut.has_sash else _waist, _get_chest(), _get_ring(_shoulders_at, Vector2(shoulder.x * 0.9, shoulder.y)), _get_collar()])
	return _outline


## The trunk from the sash to the collar.
func paint_trunk() -> void:
	var a := _a
	var is_bare: bool = _cut.sleeve <= 0.0
	var cloth := a.color(SidePalette.SKIN if is_bare else SidePalette.COAT)
	var dark := a.color(SidePalette.SKIN_DARK if is_bare else SidePalette.COAT_DARK)
	var chest := _get_chest()
	var collar := _get_collar()
	var outline := _get_outline()
	# From above the trunk hides the far side of its sash.
	var is_sash_under := a.solid.up.dot(a.view.out) > 0.0
	if _cut.has_sash and is_sash_under:
		_paint_sash()
	a.brush.draw(outline, cloth)
	if not a.s.is_plain:
		a.shade(outline, dark)
		a.brush.canvas.push_clip(outline)
		if is_bare:
			_paint_muscles(dark)
		elif _costume != null:
			_paint_shoulder_light()
			SideCostumePainter.paint_above(a.brush, a.s, _get_trunk_chart(outline), false)
		else:
			_paint_collar(chest, collar)
			_paint_shoulder_light()
		a.brush.canvas.pop_clip(1)
	if a.s.look.outfit == SideLook.Outfit.KASAYA:
		_paint_robe(outline)
	if a.s.look.has_armor:
		_paint_plates(outline, chest)
	if not is_neck_apart():
		paint_neck()
	if _cut.has_sash and not is_sash_under:
		_paint_sash()
	if a.s.look.has_beads:
		_paint_beads()


func _paint_shoulder_light() -> void:
	var a := _a
	var ridge := PackedVector2Array()
	for share: float in [0.12, 0.3, 0.5, 0.7, 0.88]:
		var up := sin(PI * share) * 1.4
		ridge.append(a.view.project(a.joint(SideRig.SH, 1).lerp(a.joint(SideRig.SH, 0), share) + a.solid.up * (a.shape.arm.x * 0.6 + up) - a.solid.ahead * 1.2))
	a.brush.trim(SideBrush.curve(ridge.slice(3)), a.color(SidePalette.COAT_LIGHT), 1.5)


# From both sides of the neck down to the middle of the chest.
func _paint_collar(chest: PackedVector3Array, collar: PackedVector3Array) -> void:
	var a := _a
	var solid := a.solid
	var is_crossed: bool = _cut.is_crossed
	var front := solid.at[SideRig.WAIST] + solid.ahead * (a.shape.waist.y + a.shape.belly)
	var middle := _chest_at + solid.ahead * (a.shape.chest.y + a.shape.bust + a.shape.belly * 0.4)
	for side: float in ([-1.0, 1.0] if is_crossed else []):
		var root := solid.at[SideRig.NECK] + solid.side * side * (a.shape.neck + 0.6) - solid.up * 1.2
		var nape := solid.at[SideRig.NECK] - solid.ahead * (a.shape.neck + 0.8)
		var points := PackedVector3Array([nape, root, middle.lerp(root, 0.45) + solid.ahead * 1.4, middle + solid.side * -side * 1.6, front - solid.side * side * 3.0])
		var ways := PackedVector3Array([solid.up, solid.up + solid.side * side, solid.up * 0.8 + solid.ahead, solid.ahead + solid.up * 0.3, solid.ahead])
		a.trace(points, ways, a.color(SidePalette.COAT_DARK), 3.2)
		a.trace(points, ways, a.color(SidePalette.LINING if side < 0.0 else _cut.edge), 1.7)
	if not is_crossed:
		a.trace(collar, _all_out(collar, solid.at[SideRig.NECK]), a.color(SidePalette.COAT_DARK), 1.4)


func _all_out(points: PackedVector3Array, from: Vector3) -> PackedVector3Array:
	var ways := PackedVector3Array()
	for point: Vector3 in points:
		ways.append((point - from).normalized() + _a.solid.up)
	return ways


func _paint_muscles(dark: Color) -> void:
	var a := _a
	var solid := a.solid
	var front := _chest_at + solid.ahead * (a.shape.chest.y + a.shape.bust)
	var back := _chest_at - solid.ahead * a.shape.chest.y
	for side: float in [-1.0, 1.0]:
		var out := solid.side * side
		a.trace(PackedVector3Array([front + solid.up * 1.0, front + out * 5.0 - solid.up * 2.0, front + out * 10.0 - solid.ahead * 2.0 + solid.up * 2.0]), PackedVector3Array([solid.ahead, solid.ahead + solid.up * 0.2, solid.ahead + out]), dark, 1.2)
		a.trace(PackedVector3Array([back + out * 3.0 + solid.up * 7.0, back + out * 7.0 + solid.up * 3.0, back + out * 5.0 - solid.up * 3.0]), PackedVector3Array([solid.up - solid.ahead, solid.up - solid.ahead, -solid.ahead]), dark, 1.1)
	a.trace(PackedVector3Array([back + solid.up * 9.0, back, back - solid.up * 9.0]), PackedVector3Array([solid.up - solid.ahead, -solid.ahead, -solid.ahead]), dark, 1.2)


## Lying with the feet to us, the head is beyond the trunk and the neck
## between them: a part of its own then.
func is_neck_apart() -> bool:
	return _a.solid.up.dot(_a.view.out) < 0.0


func paint_neck() -> void:
	var a := _a
	var skull := a.solid.head * Vector3(-1.5, -5.0, 0.0)
	a.brush.draw(a.view.limb(a.solid.at[SideRig.NECK] - a.solid.up * 1.6, skull, a.shape.neck, a.shape.neck), a.color(SidePalette.SKIN_SHADE))


func _paint_sash() -> void:
	const OUT: float = 0.9
	var a := _a
	var band := a.view.loft([_get_belt(-2.8, OUT), _get_belt(2.2, OUT)])
	a.brush.draw(band, a.color(SidePalette.SASH))
	a.shade(band, a.color(SidePalette.SASH_DARK), Vector2(2.6, -1.4))


# Round the waist, `up` from the middle of the sash and `out` of the body.
func _get_belt(up: float, out: float) -> PackedVector3Array:
	var solid := _a.solid
	var middle := solid.at[SideRig.WAIST].lerp(solid.at[SideRig.PELVIS], 0.42)
	return _get_ring(middle + solid.up * up, _a.shape.waist + Vector2.ONE * out, _a.shape.belly)


# A monk's robe goes over the left shoulder; the right one shows the brown
# under it.
func _paint_robe(outline: PackedVector2Array) -> void:
	const HALF: float = 9.0
	var a := _a
	var shoulder := a.joint(SideRig.SH, SideRig.NEAR)
	a.brush.canvas.push_clip(outline)
	a.brush.draw(a.view.limb(a.solid.at[SideRig.NECK] + a.solid.side * 2.0, shoulder - a.solid.up * 7.0, HALF * 0.7, HALF), a.color(SidePalette.WRAP), 2.0)
	a.brush.canvas.pop_clip(1)
	a.brush.line(outline, SideBrush.INK, SideBrush.LINE, true)


func _paint_plates(outline: PackedVector2Array, chest: PackedVector3Array) -> void:
	const PLATE := Color("8f9bb0")
	const PLATE_DARK := Color("5f6a84")
	const PLATE_LIGHT := Color("c9d2e0")
	const ROWS: Array[float] = [-0.5, -0.1, 0.3, 0.7]
	var a := _a
	var solid := a.solid
	var shape := a.shape
	a.brush.canvas.push_clip(outline)
	var neck := a.view.dot(solid.at[SideRig.NECK] - solid.up * 1.5, shape.neck + 3.4)
	a.brush.canvas.push_cut(neck)
	a.brush.fill(outline, a.color(SidePalette.STEEL) if a.s.is_plain else PLATE)
	a.shade(outline, PLATE_DARK)
	for row: float in ROWS:
		var at := _chest_at.lerp(_shoulders_at, row)
		var ring := _get_ring(at, shape.chest.lerp(shape.shoulder, clampf(row, 0.0, 1.0)), shape.bust + shape.belly * 0.4)
		a.trace(ring + ring.slice(0, 1), _all_out(ring + ring.slice(0, 1), at), SideBrush.INK, 0.9)
	a.brush.trim(SideBrush.curve(a.view.project_all(PackedVector3Array([chest[1] + solid.up * 3.0, chest[2] + solid.up * 4.0, chest[3] + solid.up * 4.0]))), PLATE_LIGHT, 1.2)
	a.brush.canvas.pop_clip(2)
	a.brush.line(outline, SideBrush.INK, SideBrush.LINE, true)


func _paint_beads() -> void:
	const COUNT: int = 16
	var a := _a
	var solid := a.solid
	var middle := solid.at[SideRig.NECK].lerp(_chest_at + solid.ahead * a.shape.chest.y, 0.42)
	var down := (_chest_at + solid.ahead * (a.shape.chest.y + a.shape.bust + 1.0) - solid.at[SideRig.NECK]) * 0.55
	for index: int in COUNT:
		var angle := TAU * index / COUNT
		var at := middle + solid.side * (a.shape.neck + 2.4) * cos(angle) + down * sin(angle)
		if (at - _chest_at).dot(a.view.out) > 2.0:
			a.brush.draw(a.view.dot(at, 1.2), a.color(SidePalette.BEADS), 1.6)


## From the shoulder to the cuff; the hand is painted apart, over what it
## holds.
func paint_arm(side: int) -> void:
	var a := _a
	var view := a.view
	var radii := a.shape.arm
	var is_far := side == a.s.far
	var shoulder := a.joint(SideRig.SH, side) + a.solid.side * (0.6 if side == SideRig.NEAR else -0.6)
	var elbow := a.joint(SideRig.EL, side)
	var wrist := a.joint(SideRig.WR, side)
	var skin := a.color(SidePalette.SKIN)
	var is_monk := a.s.look.outfit == SideLook.Outfit.KASAYA and side == SideRig.NEAR
	var coat := a.color(SidePalette.WRAP if is_monk else SidePalette.COAT_FAR if is_far and not a.s.is_plain and not a.s.frame.body.has_belly else SidePalette.COAT)
	var dark := a.color(SidePalette.WRAP_DARK if is_monk else SidePalette.COAT_DARK)
	var sleeve: float = _cut.sleeve
	if sleeve < 1.0:
		a.brush.add(view.limb(shoulder, elbow, radii.x, radii.y), skin)
		a.brush.add(view.limb(elbow, wrist, radii.y * 0.95, radii.z * 0.9), skin)
		a.brush.shade_under(view.project(elbow), view.project(wrist), radii.y, a.color(SidePalette.SKIN_DARK), 1.0)
		a.brush.flush(_LINE)
		_join_wrist(side, skin)
	if sleeve > 0.0:
		var loose := 1.18 if sleeve < 1.0 else 1.0
		var end := elbow.lerp(wrist, clampf(sleeve * 2.0 - 1.0, 0.0, 1.0))
		a.brush.add(view.limb(shoulder, elbow, radii.x * loose, radii.y * loose), coat)
		if sleeve > 0.5:
			a.brush.add(view.limb(elbow, end, radii.y * loose, radii.z * 1.1 * loose), coat)
			a.brush.shade_under(view.project(elbow), view.project(end), radii.y, dark, 1.0)
		if _cut.cuff == Cuff.WIDE:
			_add_wide_cuff(side, elbow, wrist, coat)
		a.brush.flush(_LINE)
	if not a.s.look.has_armor and get_arm_depth(side) > get_trunk_depth():
		_join_shoulder(shoulder, radii.x, coat if sleeve > 0.0 else skin)
	_paint_cuff(side, elbow, wrist)
	if a.s.look.has_armor:
		_paint_shoulder_plate(shoulder, elbow, side)


# The arm grows out of the trunk: no line between them on the shoulder.
func _join_shoulder(shoulder: Vector3, radius: float, tone: Color) -> void:
	var neck := _a.solid.at[SideRig.NECK]
	var inwards := (neck - shoulder).limit_length(radius * 1.5)
	_a.brush.canvas.push_clip(_get_outline())
	_a.brush.fill(_a.view.limb(shoulder, shoulder + inwards, radius * 0.86, radius * 0.7), tone)
	_a.brush.canvas.pop_clip(1)


# The sleeve opens towards the wrist, its corner hanging below.
func _add_wide_cuff(side: int, elbow: Vector3, wrist: Vector3, coat: Color) -> void:
	var a := _a
	var along := (wrist - elbow).normalized()
	var hang := (Vector3.DOWN - along * Vector3.DOWN.dot(along)) * 8.5
	var points := PackedVector3Array([elbow + along.cross(hang.normalized()) * 2.4, elbow - along.cross(hang.normalized()) * 2.4])
	var across := along.cross(hang.normalized() if hang.length() > 0.1 else a.solid.side) * 3.4
	for index: int in 10:
		var angle := TAU * index / 10
		points.append(wrist + hang * 0.42 + across * cos(angle) + hang * 0.62 * sin(angle))
	a.brush.add(AboveView.enclose(a.view.project_all(points)), coat)
	a.brush.shade_line(a.view.project_all(PackedVector3Array([wrist + across + hang * 0.4, wrist + hang, wrist - across + hang * 0.4])), 2.6, a.color(SidePalette.SASH))


func _paint_cuff(side: int, elbow: Vector3, wrist: Vector3) -> void:
	var a := _a
	var radii := a.shape.arm
	match _cut.cuff:
		Cuff.BRACER:
			var tone := SidePalette.SASH if a.s.look.outfit == SideLook.Outfit.ROBE else SidePalette.TRIM
			a.brush.draw(a.view.limb(elbow.lerp(wrist, 0.45), wrist, radii.y, radii.z * 1.12), a.color(tone))
			a.brush.trim(_across_bone(elbow, wrist, 0.52, radii.y * 0.95), a.color(SidePalette.GOLD), 1.1)
			a.brush.trim(_across_bone(elbow, wrist, 0.94, radii.z), a.color(SidePalette.GOLD), 1.1)
		Cuff.WRAPPED:
			a.brush.draw(a.view.limb(elbow.lerp(wrist, 0.5), wrist, radii.z * 1.15, radii.z), a.color(SidePalette.WRAP))
			for share: float in [0.62, 0.8]:
				a.brush.trim(_across_bone(elbow, wrist, share, radii.z), a.color(SidePalette.WRAP_DARK), 0.8)
		Cuff.PLAIN:
			if _cut.sleeve >= 0.8:
				a.brush.trim(_across_bone(elbow, wrist, _cut.sleeve * 0.95, radii.z * 1.1), a.color(_cut.edge), 1.5)


func _across_bone(from: Vector3, to: Vector3, share: float, half: float) -> PackedVector2Array:
	var at := from.lerp(to, share)
	return SideBrush.across(_a.view.project(at), _a.view.project(from), _a.view.project(to), half * _a.view.get_size(at))


# Three plates, one below the other.
func _paint_shoulder_plate(shoulder: Vector3, elbow: Vector3, _side: int) -> void:
	const PLATES: Array[Color] = [Color("5f6a84"), Color("7a86a0"), Color("a5b0c4")]
	var a := _a
	for index: int in PLATES.size():
		var at := shoulder.lerp(elbow, 0.5 - 0.24 * index)
		var wide := a.shape.arm.x * (1.42 - 0.06 * index)
		a.brush.draw(a.view.limb(at, shoulder.lerp(elbow, 0.1 - 0.05 * index), wide, wide * 0.96), a.color(SidePalette.STEEL) if a.s.is_plain else PLATES[index])
	a.brush.trim(PackedVector2Array([a.view.project(shoulder) + Vector2(0.6, -3.6), a.view.project(shoulder) + Vector2(3.4, -1.6)]), Color("dfe6f0"), 1.2)


## Palm, fingers and thumb of a hand that holds nothing.
func paint_hand(side: int) -> void:
	var a := _a
	var radius := a.shape.hand
	var wrist := a.joint(SideRig.WR, side)
	var palm := a.joint(SideRig.HA, side)
	var tips := a.joint(SideRig.FI, side)
	var open := a.s.v[SidePose.OPEN + side]
	var skin := a.color(SidePalette.SKIN_FAR if side == a.s.far and not a.s.is_plain else SidePalette.SKIN)
	var inwards := a.solid.side * (-1.0 if side == SideRig.NEAR else 1.0)
	a.brush.add(a.view.limb(wrist, palm, radius * 0.8, radius), skin)
	a.brush.add(a.view.limb(palm, palm.lerp(tips, lerpf(0.45, 1.0, open)), radius, radius * 0.72), skin)
	a.brush.add(a.view.limb(palm.lerp(wrist, 0.4), palm.lerp(tips, 0.4) + inwards * radius * 0.8 + a.solid.ahead * 0.8, radius * 0.45, radius * 0.38), skin)
	a.brush.flush(_LINE)
	_join_wrist(side, skin)


# Bare, arm and hand are one, whichever was painted first.
func _join_wrist(side: int, skin: Color) -> void:
	if _cut.sleeve >= 0.8 or _cut.cuff != Cuff.PLAIN:
		return
	var wrist := _a.joint(SideRig.WR, side)
	var from := _a.joint(SideRig.EL, side).lerp(wrist, 0.7)
	_a.brush.fill(_a.view.limb(from, wrist.lerp(_a.joint(SideRig.HA, side), 0.4), _a.shape.arm.z * 0.85, _a.shape.hand * 0.7), skin)
