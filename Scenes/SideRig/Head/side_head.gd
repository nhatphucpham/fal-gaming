class_name SideHead
extends RefCounted
## A head from any side: back to front, what lies under it, the skull, the
## face, the hair, the ear and what lies over it. The base paints what all
## heads share; a type of character sets its numbers in `_prepare` and adds
## its own knots, hats, beards and wrinkles in the `_paint_*` steps.
## [codeblock]
## SideHeads.make(brush, subject).paint()
## [/codeblock]

enum View { SIDE, QUARTER, FRONT, BACK }

const OUTLINE: float = SideBrush.LINE * 2.0
## Below this height a line behind the ear would cut the hair in two, and
## the bald skull off its neck.
const _GAP_SIDE := "M-5.4-6.4L-1-6.4L-1 4L-5.4 4Z"
const _GAP_QUARTER := "M-5.4-6.6L-1-6.6L-1 4L-5.4 4Z"
const _NAPE_GAP := "M-30-6.8L-3-6.8L-3 9L-30 9Z"
## Where the half-turned ear lies from the one in profile.
const _QUARTER_EAR: float = -3.3
## Degrees a head is bowed for all of what shows of it from the front.
const _FULL_BOW: float = 52.0
## How hair lies on each head when it is tied; combed back on the others.
const _TIED: Dictionary[SideBody.Head, SideHairCut.Kind] = {
	SideBody.Head.WOMAN: SideHairCut.Kind.FRINGE, SideBody.Head.CHILD: SideHairCut.Kind.FRINGE, SideBody.Head.OLD_WOMAN: SideHairCut.Kind.PARTED, SideBody.Head.GAUNT: SideHairCut.Kind.MATTED,
}

var view: View
var skull: SideSkull
var cut: SideHairCut
var features: SideFeatures
var expression: SideExpression

var _brush: SideBrush
var _s: SideSubject
## Cheeks are always a little red, and redder with a blush.
var _cheek_color := Color.TRANSPARENT

static var _turned: Dictionary[String, Array] = {}
static var _on_faces: Dictionary[String, Array] = {}


func _init(brush: SideBrush, s: SideSubject) -> void:
	_brush = brush
	_s = s
	skull = SideSkull.get_skull(s.frame.body.head, s.look.visage)
	view = View.QUARTER if s.is_quarter else (View.SIDE if s.is_side else (View.BACK if s.is_back else View.FRONT))
	cut = SideHairCut.get_cut(SideHairCut.Kind.FRINGE)
	expression = _read_expression()
	SideFeeling.lay_over(expression, s)
	if not s.is_plain:
		s.face.flow(expression)
	var is_fine := s.look.visage != null and s.look.visage.fine != null
	features = SideFineFeatures.new(brush, s, skull, expression) if is_fine else SideFeatures.new(brush, s, skull, expression)
	features.visage = s.look.visage
	_prepare()
	if s.look.visage != null:
		_take_visage(s.look.visage)
	if _get_hairdo() != null:
		cut = SideHairCut.get_cut(_get_hairdo().get_kind(get_tied_cut(s.frame.body.head), _hides_top()))
	features.hides_mouth = features.hides_mouth or SideRace.has_fur(get_race())
	if SideHat.hides_hair(s.look.hat):
		cut = SideHairCut.get_cut(SideHairCut.Kind.COVERED)


func paint() -> void:
	var place := get_place()
	_move(place)
	SideHat.paint_under(self)
	_paint_pins(false)
	SideMarkPainter.paint_lumps(_brush, _s, SideSpots.on_head(view), false)
	if _get_hairdo() != null:
		_paint_hairdo(false)
	elif not _hides_top():
		_paint_under()
	if view == View.QUARTER and cut.covers_ears:
		_fill_all(cut.far_quarter, true)
	if _s.is_plain:
		_paint_plain()
	elif view == View.BACK:
		_paint_back()
	elif view == View.FRONT:
		_paint_front()
	else:
		_paint_turned()
	if _get_hairdo() != null:
		_paint_hair_details()
		_paint_hairdo(true)
		_paint_cloth()
	elif not _hides_top():
		_paint_over()
	_paint_locks()
	SideMarkPainter.paint_lumps(_brush, _s, SideSpots.on_head(view), true)
	if not _hides_top():
		SideRace.paint_top(self)
	_paint_pins(true)
	SideHat.paint(self)
	_brush.canvas.transform = _brush.place


## Hair behind the neck, seen from the front: before neck and body.
func paint_nape() -> void:
	if view != View.FRONT or cut.nape.is_empty():
		return
	_move(get_place())
	for part: PackedVector2Array in cut.nape:
		_put_shape(part, _get_nape_color())
	_brush.canvas.transform = _brush.place


## The falls of its hairdo that `is_wanted` (func(fall) -> bool), drawn in the
## figure's space.
func paint_falls(is_wanted: Callable) -> void:
	const BROAD: float = 1.55
	var cord := _s.strands[SideStrands.HAIR]
	if cord.size() < 2:
		return
	var place := get_place()
	var spots := SideSpots.on_head(view)
	_brush.canvas.transform = _brush.place
	for fall: SideHairdo.Fall in _get_hairdo().falls:
		if is_wanted.call(fall):
			var line := SideHairdo.hang(cord, fall, place * (spots.see.call(fall.get_root(_hides_top())) as Vector2), _s.frame.face * absf(_s.frame.cosine))
			SideHairdo.paint_fall(_brush, _s.colors, line, fall, lerpf(1.0, BROAD, absf(_s.frame.sine)) * _s.frame.body.head_size)


func get_place() -> Transform2D:
	if view == View.FRONT or view == View.BACK:
		var middle := Vector2(-skull.offset.x, maxf(_get_dip(), _get_bow_dip()))
		var straight := skull.get_place(_s, _s.frame.head_facing, middle)
		if features.visage != null and features.visage.fine != null:
			straight *= Transform2D(0.0, Vector2(features.visage.fine.front_width, 1.0), 0.0, Vector2.ZERO)
		return straight
	var turn := _s.frame.head_facing if _s.is_full else _s.frame.head_turn
	if view == View.SIDE and features.visage != null and features.visage.fine != null:
		turn += features.visage.fine.nod
	var place := skull.get_place(_s, turn)
	return place * Transform2D(0.0, Vector2(-0.7, 0.0)) if view == View.QUARTER else place


## The face's outline on the figure: what lies on it has no line there.
func get_face() -> PackedVector2Array:
	return get_place() * (skull.face_quarter if view == View.QUARTER else skull.face_side)


func _read_expression() -> SideExpression:
	return SideExpression.new(_s)


## Its cut and the numbers of its features.
func _prepare() -> void:
	pass


# Its own face goes over that of its type.
func _take_visage(visage: SideVisage) -> void:
	features.visage = visage
	features.eye_size *= visage.eye_size
	features.has_bags = features.has_bags or visage.has_bags
	if visage.brow_color.a > 0.0:
		features.brow_color = visage.brow_color
	if visage.lip_color.a > 0.0:
		features.lip_color = visage.lip_color
	if visage.cheek.a > 0.0:
		_cheek_color = visage.cheek


## How much lower a nodding head is seen from front or back.
func _get_dip() -> float:
	return 0.0


## How far the head is bowed to us, 1 at 60 degrees; below 0 it is thrown back.
func get_bow() -> float:
	const REST: float = 8.0
	const MOST: float = 1.6
	if view == View.BACK or view == View.SIDE:
		return 0.0
	var turn := rad_to_deg(_s.frame.head_turn - _s.frame.rotation)
	return clampf((turn - clampf(turn, -REST, REST)) / _FULL_BOW, -0.5, MOST) * maxf(0.0, _s.frame.sine)


# A bowed head comes towards us, and so down before the neck.
func _get_bow_dip() -> float:
	const HEIGHT: float = 9.0
	const AHEAD: float = 2.0
	if view != View.FRONT:
		return 0.0
	var turn := deg_to_rad(maxf(0.0, get_bow()) * _FULL_BOW)
	return HEIGHT * (1.0 - cos(turn)) + AHEAD * sin(turn)


## Of the hair behind the neck.
func _get_nape_color() -> Color:
	return _s.colors[SidePalette.HAIR]


## A hat covers knots, ribbons and flowers; heads with a hat made to go with
## them say so.
func _hides_top() -> bool:
	return not SideHat.is_bare_topped(_s.look.hat)


func _paint_pins(is_over: bool) -> void:
	if not _s.look.accessories.is_empty():
		var has_ears := not cut.covers_ears and not SideHat.hides_hair(_s.look.hat)
		SideAccessoryPainter.paint_pins(_brush, _s, SideSpots.on_head(view), is_over, _hides_top(), has_ears, cut.bulk)


# A front and a profile path, each as this view of this skull has it.
func _get_face_lines(front: String, side: String) -> Array[PackedVector2Array]:
	var path := side if view == View.SIDE else front
	if path == "":
		return []
	var key := "%d:%d:%d:%s" % [view, _s.frame.body.head, skull.get_instance_id(), path]
	if not _on_faces.has(key):
		_on_faces[key] = SideOutline.read_bent(path, skull.bend_side if view == View.SIDE else (skull.bend_front if view == View.FRONT else skull.turn_front))
	return _on_faces[key]


func _get_hairdo() -> SideHairdo:
	return _s.look.hairdo


static func get_tied_cut(kind: SideBody.Head) -> SideHairCut.Kind:
	return _TIED.get(kind, SideHairCut.Kind.SWEPT)


# Knots, and what falls beside the face, on this side of the head or behind.
func _paint_hairdo(is_over: bool) -> void:
	var hairdo := _get_hairdo()
	var spots := SideSpots.on_head(view)
	paint_falls(func(fall: SideHairdo.Fall) -> bool: return fall.root.z != 0.0 and (spots.get_lead(fall.root) > 0.0) == is_over)
	_move(get_place())
	if not _hides_top():
		hairdo.paint_top(_brush, _s.colors, spots, is_over)


# Light on a hairdo; other hair has its head's.
func _paint_shine() -> void:
	if _get_hairdo() == null:
		_paint_strands()
		return
	var is_turned := view == View.FRONT or view == View.BACK
	if cut.is_bald:
		_streak("M-5.4-18.6Q-3.6-21-.6-21.2" if is_turned else "M0-20.8Q4-20.8 6-18.8", _s.colors[SidePalette.SKIN_LIGHT], 1.1)
		return
	if _get_hairdo().has_own_light():
		return
	for path: String in cut.get_shine(view):
		_streak(path, _s.colors[SidePalette.HAIR_LIGHT], 0.9)


## A band or a cloth tied round the head.
func _paint_cloth() -> void:
	if _s.look.has_headband and not _hides_top():
		SideHeadband.paint(self)


## Strands beside the face, before what is pinned on and the hat.
func _paint_locks() -> void:
	pass


# Locks and fine lines of a hairdo, over its cut. Under a hat only those
# before the face are left.
func _paint_hair_details() -> void:
	if _s.is_plain or SideHat.hides_hair(_s.look.hat):
		return
	for detail: SideHairDetail in _get_hairdo().details:
		if detail.is_of_front or not _hides_top():
			detail.paint(_brush, _s.colors, view)


## Knots behind the head.
func _paint_under() -> void:
	pass


## Shade and stubble on the skin, kept inside the face.
func _paint_tone() -> void:
	pass


## Wrinkles and the like, before the mouth.
func _paint_on_face() -> void:
	pass


## Beards, after the mouth and before the hair.
func _paint_lower() -> void:
	pass


## Light in the hair, before the ear.
func _paint_strands() -> void:
	pass


## Ribbons and flowers.
func _paint_over() -> void:
	pass


func _paint_plain() -> void:
	var is_back := view == View.BACK
	if is_back:
		_fill_all(cut.back, false)
		return
	if view == View.FRONT:
		_fill_all(cut.behind, false)
	_brush.fill([skull.face_side, skull.face_quarter, skull.face_front][view], _s.colors[SidePalette.SKIN])
	if view == View.FRONT:
		_fill_all(cut.front + cut.locks, false)
	else:
		_fill_all(cut.quarter if view == View.QUARTER else cut.side, false)


# In profile, or half turned towards us.
func _paint_turned() -> void:
	var is_quarter := view == View.QUARTER
	var skin := _s.colors[SidePalette.SKIN]
	var face := skull.face_quarter if is_quarter else skull.face_side
	var hair := cut.quarter if is_quarter else cut.side
	_ink_turned(is_quarter, hair)
	if not is_quarter:
		_brush.fill(skull.base_side, skin)
		_ink_jaw(skull.jaw_side, face)
	_brush.fill(face, skin)
	if is_quarter:
		_ink_jaw(skull.jaw_quarter, face)
	_brush.canvas.push_clip(face)
	_brush.fill(skull.jaw_shade_quarter if is_quarter else skull.jaw_shade_side, _s.colors[SidePalette.SKIN_DARK])
	if is_quarter:
		_ink_jaw(skull.jaw_quarter, face)
	_paint_tone()
	_paint_relief()
	_cast_hair(hair + cut.quarter_locks if is_quarter else hair, Vector2(0.8, 1.0))
	_paint_cheeks()
	_paint_flush(face)
	_paint_dread(face)
	_paint_sores(is_quarter)
	_brush.canvas.pop_clip(1)
	if is_quarter:
		_paint_quarter_face()
	else:
		_paint_side_face(face)
	SideRace.paint_face(self, expression)
	_paint_lower()
	SideAccessoryPainter.paint_face(_brush, _s, _get_face_lines)
	_fill_all(hair, false)
	_shade_hair(hair)
	_paint_shine()
	if not cut.covers_ears:
		features.paint_side_ear(_QUARTER_EAR if is_quarter else 0.0)
	if is_quarter and not cut.covers_ears:
		_fill_all(cut.far_quarter + cut.quarter_locks, false)


func _ink_turned(is_quarter: bool, hair: Array[PackedVector2Array]) -> void:
	var canvas := _brush.canvas
	canvas.push_cut(SideOutline.read_shape(_NAPE_GAP if cut.is_bald else (_GAP_QUARTER if is_quarter else _GAP_SIDE)))
	for part: PackedVector2Array in hair:
		_brush.ink(part, OUTLINE)
	_brush.line_around(skull.rim_quarter if is_quarter else skull.rim_side, 0.0, SideBrush.LINE * 1.6)
	canvas.pop_clip(1)


# The jaw's line is an outline of its own that runs out towards the ear; of
# it shows what lies as near to the face as a line is wide.
func _ink_jaw(jaw: PackedVector2Array, face: PackedVector2Array) -> void:
	_brush.canvas.push_clip(jaw)
	_brush.ink(face, OUTLINE)
	_brush.canvas.pop_clip(1)


func _paint_side_face(face: PackedVector2Array) -> void:
	features.paint_side_nose()
	features.paint_side_folds()
	features.paint_side_eye()
	_paint_on_face()
	if not features.hides_mouth:
		_paint_mouth(face)
	SideMarkPainter.paint_on_skin(_brush, _s, _get_face_lines, PackedVector2Array())
	if expression.is_crying:
		features.paint_tear(6.8)


func _paint_quarter_face() -> void:
	_shift_features(true)
	features.paint_folds(6.0, 0.8)
	features.paint_eyes(true)
	features.paint_quarter_nose()
	_paint_on_face()
	if not features.hides_mouth:
		_paint_mouth(PackedVector2Array())
	SideMarkPainter.paint_on_skin(_brush, _s, _get_face_lines, PackedVector2Array())
	if expression.is_crying:
		features.paint_tear(2.2)
	_move(get_place())


## The mouth where the view has it; from the side the profile cuts it.
func _paint_mouth(face: PackedVector2Array) -> void:
	const SIDE_MIDDLE: float = 9.9
	match view:
		View.SIDE:
			_brush.canvas.push_clip(face)
			features.paint_mouth(SIDE_MIDDLE, 1.0, true)
			_brush.canvas.pop_clip(1)
		View.QUARTER:
			features.paint_mouth(6.0, 0.9)
		_:
			features.paint_mouth(0.0, 1.1)


func _paint_front() -> void:
	var skin := _s.colors[SidePalette.SKIN]
	_fill_all(cut.behind, true)
	if not cut.covers_ears:
		features.ink_ears()
	for part: PackedVector2Array in cut.front:
		if not cut.covers_ears:
			_brush.ink(part, OUTLINE)
	_brush.ink(skull.face_front, SideBrush.LINE * 1.8)
	if not cut.covers_ears:
		features.fill_ears(true)
	_brush.fill(skull.face_front, skin)
	_brush.canvas.push_clip(skull.face_front)
	_brush.fill(skull.cheek_shade_front, _s.colors[SidePalette.SKIN_DARK])
	_paint_tone()
	_paint_relief()
	_cast_hair(cut.front + cut.locks, Vector2(-0.5, 1.0))
	_paint_cheeks()
	_paint_flush(skull.face_front)
	_paint_dread(skull.face_front)
	_paint_sores(false)
	_brush.canvas.pop_clip(1)
	_shift_features(false)
	features.paint_folds(0.0, 1.0)
	features.paint_eyes(false)
	features.paint_front_nose()
	_paint_on_face()
	if not features.hides_mouth:
		_paint_mouth(PackedVector2Array())
	SideMarkPainter.paint_on_skin(_brush, _s, _get_face_lines, skull.face_front)
	if expression.is_crying:
		features.paint_tear(4.6)
		features.paint_tear(-4.6)
	SideRace.paint_face(self, expression)
	_paint_lower()
	SideAccessoryPainter.paint_face(_brush, _s, _get_face_lines)
	_move(get_place())
	_fill_all(cut.front + cut.locks, false)
	_paint_crown()
	_shade_hair(cut.front)
	_paint_shine()


func _paint_back() -> void:
	if not cut.covers_ears:
		features.ink_ears()
	for part: PackedVector2Array in cut.back:
		_brush.ink(part, OUTLINE)
	if not cut.covers_ears:
		features.fill_ears(false)
	if cut.is_bald:
		_brush.fill(cut.back[0], _s.colors[SidePalette.SKIN])
		_brush.canvas.push_clip(cut.back[0])
		_brush.fill(SideOutline.read_shape("M-12-26L-7-25Q-9.4-12-5-5.4L-1-2L-12 0Z"), _s.colors[SidePalette.SKIN_DARK])
		_brush.canvas.pop_clip(1)
	else:
		_fill_all(cut.back, false)
		_shade_hair(cut.back)
	_paint_shine()


# Its lower back turns away from the light.
func _shade_hair(hair: Array[PackedVector2Array]) -> void:
	if features.visage == null or features.visage.relief == 0.0 or cut.is_bald:
		return
	for part: PackedVector2Array in hair:
		_brush.shade_edge(part, Color(SidePalette.INK, 0.3 * features.visage.relief), Vector2(2.6, -2.2))


func _paint_relief() -> void:
	if features.visage != null and features.visage.relief > 0.0 and not _s.is_plain:
		SideRelief.new(_brush, _s.colors, features.visage.relief).paint(view, skull)


func _paint_cheeks() -> void:
	var color := _cheek_color
	if color.a == 0.0:
		if expression.blush < 0.02:
			return
		color = Color(SidePalette.BLUSH, 0.0)
	color.a = clampf(color.a + 0.55 * expression.blush, 0.0, 0.9)
	if features.visage != null and features.visage.fine != null:
		_paint_rouge(color)
		return
	match view:
		View.SIDE:
			features.paint_blush(5.4, 2.1, color)
		View.QUARTER:
			features.paint_blush(1.4, 2.0, color)
			features.paint_blush(8.3, 0.8, color)
		_:
			features.paint_blush(-5.8, 2.0, color)
			features.paint_blush(5.8, 2.0, color)


# Brushed on along the cheekbone, up to the temple, softest at its edge.
func _paint_rouge(color: Color) -> void:
	const SOFT: int = 10
	const PLACES: Dictionary[View, Array] = {
		View.SIDE: [Vector3(5.6, -8.3, 0.3)], View.QUARTER: [Vector3(1.7, -8.3, 0.3), Vector3(8.2, -8.3, -0.6)],
		View.FRONT: [Vector3(-4.9, -8.3, 0.3), Vector3(4.9, -8.3, -0.3)],
	}
	for place: Vector3 in PLACES[view]:
		var is_far := view == View.QUARTER and place.x > 6.0
		for step: int in SOFT:
			var size := Vector2(0.8 if is_far else 2.1, 1.15) * (1.0 - 0.085 * step)
			_brush.fill(SideBrush.ellipse(Vector2(place.x, skull.get_height(place.y)), size, place.z, 18), Color(color, color.a / SOFT * 1.3))


# Anger goes to the head: deep red at the brow, fading towards the chin so
# that the neck still goes with it. Fur and stone do not redden.
func _paint_flush(face: PackedVector2Array) -> void:
	const BROW := Vector2(0.0, -15.0)
	const CHIN := Vector2(0.0, 0.0)
	var depth := features.get_flush_depth()
	if depth > 0.0:
		_brush.fill_faded(face, BROW, CHIN, Color(SidePalette.FLUSH, depth), Color(SidePalette.FLUSH, 0.0))


# Lines hang down from the hair, as comics have it, on skin gone purple; the
# eyes and brows lie over them.
func _paint_dread(face: PackedVector2Array) -> void:
	const BROW := Vector2(0.0, -15.5)
	const CHEEK := Vector2(0.0, -4.5)
	const TOP: float = -21.0
	const LINES_FROM: float = -10.2
	const APART: float = 1.55
	# Where each ends, uneven as if drawn by hand.
	const ENDS: PackedFloat32Array = [-7.0, -8.6, -6.4, -9.2, -7.6, -10.4, -11.6, -11.2, -12.0, -10.2, -8.0, -9.0, -6.6, -8.4]
	var depth := features.get_dread()
	if depth <= 0.0:
		return
	_brush.fill_faded(face, BROW, CHEEK, Color(SidePalette.DREAD, 0.72 * depth), Color(SidePalette.DREAD, 0.0))
	for index: int in ENDS.size():
		var x := LINES_FROM + APART * index
		var line := PackedVector2Array([Vector2(x, TOP), Vector2(x, lerpf(TOP, ENDS[index], depth))])
		_brush.line(line, Color(SidePalette.DREAD_LINE, 0.75), 0.55)


# Bruises lie under the features and go where these go.
func _paint_sores(is_quarter: bool) -> void:
	if view != View.SIDE:
		_shift_features(is_quarter)
	SideMarkPainter.paint_in_skin(_brush, _s, _get_face_lines)
	_move(get_place())


# Of a bowed head we see more of the hair on top, and less of the brow.
func _paint_crown() -> void:
	const LOWER: float = 4.6
	var bow := get_bow()
	if bow <= 0.0 or cut.is_bald:
		return
	_brush.canvas.push_clip(skull.face_front)
	_move(get_place() * Transform2D(0.0, Vector2(0.0, LOWER * bow)))
	_fill_all(cut.front, false)
	_move(get_place())
	_brush.canvas.pop_clip(1)


# Looking aside or down, and turning or bowing the head, moves all features
# on the face.
func _shift_features(is_quarter: bool) -> void:
	const BOWED: float = 3.0
	const TURNED: float = 2.6
	var by := expression.shift * Vector2(0.8 if is_quarter else 1.0, 1.0)
	by += Vector2(-_s.v[SidePose.ASIDE] * TURNED * maxf(0.0, _s.frame.sine), get_bow() * BOWED)
	if by != Vector2.ZERO:
		_move(get_place() * Transform2D(0.0, by))


# The hair's shadow on the skin under it.
func _cast_hair(hair: Array[PackedVector2Array], by: Vector2) -> void:
	if cut.is_rooted:
		# None behind the ear, where the neck has its own shade.
		var is_turned := view == View.SIDE or view == View.QUARTER
		if is_turned:
			_brush.canvas.push_cut(SideOutline.read_shape("M-20-9L-1.4-9L-1.4 6L-20 6Z" if view == View.SIDE else "M-20-9L-4.4-9L-4.4 6L-20 6Z"))
		for part: PackedVector2Array in hair:
			_brush.fill(SideBrush.shifted(part, by * 0.7), Color(_s.colors[SidePalette.SKIN_DARK], 0.6))
		if is_turned:
			_brush.canvas.pop_clip(1)
		return
	for part: PackedVector2Array in hair:
		_brush.fill(SideBrush.shifted(part, by), _s.colors[SidePalette.SKIN_DARK])


func _fill_all(parts: Array[PackedVector2Array], has_ink: bool) -> void:
	var color := _s.colors[SidePalette.SKIN if cut.is_bald else SidePalette.HAIR]
	if has_ink:
		for part: PackedVector2Array in parts:
			_brush.ink(part, OUTLINE)
	for part: PackedVector2Array in parts:
		_brush.fill(part, color)


func _move(place: Transform2D) -> void:
	_brush.canvas.transform = _brush.place * place


## A path of the profile as the half-turned head has it.
func turn_path(path: String) -> Array[PackedVector2Array]:
	if view != View.QUARTER:
		return SideOutline.read(path)
	if not _turned.has(path):
		_turned[path] = SideOutline.read_bent(path, SideSkull.side_to_quarter)
	return _turned[path]


## An inked and filled shape; `path` in the profile's space unless it is
## seen from front or back.
func _put(path: String, color: Color, width: float = OUTLINE) -> void:
	for part: PackedVector2Array in turn_path(path):
		_brush.ink(part, width)
		_brush.fill(part, color)


func _put_shape(points: PackedVector2Array, color: Color, width: float = OUTLINE) -> void:
	_brush.ink(points, width)
	_brush.fill(points, color)


## Fine lines, in the same space.
func _streak(path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in turn_path(path):
		_brush.trim(part, color, width)


## For what is worn on it: an inked shape with its side away from the light.
func put_shaded(path: String, color: Color, shade: String) -> void:
	var points: PackedVector2Array = turn_path(path)[0]
	_put_shape(points, color)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(points)
	_brush.fill(turn_path(shade)[0], SideStoutTones.deepen(color, 0.32))
	_brush.canvas.pop_clip(1)


func put_light(path: String, color: Color, width: float) -> void:
	_streak(path, color, width)


## Drawn for this very view.
func put_piece(points: PackedVector2Array, color: Color) -> void:
	_put_shape(points, color)


func fill_piece(points: PackedVector2Array, color: Color) -> void:
	_brush.fill(points, color)


## A line drawn for this very view.
func put_line(points: PackedVector2Array, color: Color, width: float) -> void:
	_brush.trim(points, color, width)


## Ink under a line of `put_line`, see `SideBrush.line_around`.
func put_ink_around(points: PackedVector2Array, core: float, edge: float) -> void:
	_brush.line_around(points, core, edge)


func paint_turned_hat(is_over: bool) -> void:
	var hat := SideTurnedHat.find(get_hat())
	if hat == null:
		return
	if is_over:
		hat.paint(_brush, _s.colors, SideSpots.on_head(view), _s.is_plain)
	else:
		hat.paint_under(_brush, _s.colors, SideSpots.on_head(view))


## The one SideHat paints; none where the head has painted its own.
func get_hat() -> SideLook.Hat:
	return _s.look.hat


func get_race() -> SideLook.Race:
	return _s.look.race


func get_color(slot: int) -> Color:
	return _s.colors[slot]


## A hairpin: gold with a dark edge.
func _paint_pin(path: String) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		_brush.line_around(part, 1.3, 1.7)
		_brush.trim(part, _s.colors[SidePalette.GOLD], 1.3)


## Degrees the head leans ahead, as far as it moves a face seen from the
## front.
func _get_nod() -> float:
	return clampf(_s.frame.trunk.head_lean, -20.0, 40.0)


## A path drawn for the front as this view has it.
static func _get_front(path: String, is_quarter: bool) -> Array[PackedVector2Array]:
	return SideOutline.read_bent(path, SideSkull.front_to_quarter) if is_quarter else SideOutline.read(path)
