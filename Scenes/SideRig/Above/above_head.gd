class_name AboveHead
extends RefCounted
## A head seen from above: two balls for skull and jaw, the face wrapped
## round them from the lines of the front view, a cap of hair with a hairline
## and what hangs from it. Points are in the head's own space: x ahead, y
## down as in SideHeadLines, z to the near side. Hats are AboveHat's.
## [codeblock]
## AboveHead.new(subject).paint()
## [/codeblock]

## Middle and half axes.
const SKULL_AT := Vector3(-0.6, -12.2, 0.0)
const SKULL := Vector3(10.0, 11.2, 9.4)
const HAIR_AT := Vector3(-1.5, -13.4, 0.0)
const HAIR := Vector3(11.3, 11.4, 10.9)
const _JAW_AT := Vector3(4.0, -5.4, 0.0)
const _JAW := Vector3(5.4, 4.8, 5.2)
const _LINE: float = SideBrush.LINE * 2.0

## Where the hair ends round the face, in degrees round the head from its
## nose and up from its middle, from the far cheek over the brow to the near
## one: long hair with a parted fringe, swept back, cut short to the chin.
const _FRINGE: Array[Vector2] = [Vector2(-74, -60), Vector2(-66, -12), Vector2(-58, 10), Vector2(-40, 24), Vector2(-30, 16), Vector2(-16, 32), Vector2(-4, 42), Vector2(12, 30), Vector2(26, 16), Vector2(40, 24), Vector2(58, 10), Vector2(66, -12), Vector2(74, -60)]
const _SWEPT: Array[Vector2] = [Vector2(-112, -60), Vector2(-108, -16), Vector2(-84, -10), Vector2(-76, 14), Vector2(-50, 26), Vector2(-20, 32), Vector2(0, 28), Vector2(20, 32), Vector2(50, 26), Vector2(76, 14), Vector2(84, -10), Vector2(108, -16), Vector2(112, -60)]
const _SPIKY: Array[Vector2] = [Vector2(-112, -60), Vector2(-108, -14), Vector2(-84, -8), Vector2(-74, 18), Vector2(-56, 12), Vector2(-44, 28), Vector2(-28, 16), Vector2(-14, 30), Vector2(2, 18), Vector2(16, 30), Vector2(30, 16), Vector2(46, 28), Vector2(58, 12), Vector2(74, 18), Vector2(84, -8), Vector2(108, -14), Vector2(112, -60)]
const _BOB: Array[Vector2] = [Vector2(-58, -70), Vector2(-56, -10), Vector2(-50, 10), Vector2(-26, 13), Vector2(0, 15), Vector2(26, 13), Vector2(50, 10), Vector2(56, -10), Vector2(58, -70)]
## What a hood or a guard of iron leaves open.
const HOOD: Array[Vector2] = [Vector2(-70, -80), Vector2(-68, -10), Vector2(-52, 20), Vector2(0, 26), Vector2(52, 20), Vector2(68, -10), Vector2(70, -80)]

const _BLUNT: Array[Vector2] = [Vector2(-70, -56), Vector2(-58, -30), Vector2(-54, 8), Vector2(-28, 11), Vector2(0, 12), Vector2(28, 11), Vector2(54, 8), Vector2(58, -30), Vector2(70, -56)]
const _CURTAIN: Array[Vector2] = [Vector2(-56, -80), Vector2(-54, -10), Vector2(-44, 16), Vector2(-24, 34), Vector2(0, 48), Vector2(24, 34), Vector2(44, 16), Vector2(54, -10), Vector2(56, -80)]
const _PARTED: Array[Vector2] = [Vector2(-112, -60), Vector2(-108, -16), Vector2(-84, -6), Vector2(-66, 14), Vector2(-34, 28), Vector2(0, 42), Vector2(34, 28), Vector2(66, 14), Vector2(84, -6), Vector2(108, -16), Vector2(112, -60)]
const _SIDE_PART: Array[Vector2] = [Vector2(-112, -60), Vector2(-108, -14), Vector2(-84, -8), Vector2(-72, 16), Vector2(-52, 24), Vector2(-20, 30), Vector2(16, 34), Vector2(34, 46), Vector2(50, 28), Vector2(74, 16), Vector2(84, -8), Vector2(108, -14), Vector2(112, -60)]
const _SHAVED_UP: Array[Vector2] = [Vector2(-112, -60), Vector2(-108, -14), Vector2(-92, 0), Vector2(-88, 40), Vector2(-60, 62), Vector2(0, 70), Vector2(60, 62), Vector2(88, 40), Vector2(92, 0), Vector2(108, -14), Vector2(112, -60)]
const _CURLY: Array[Vector2] = [Vector2(-76, -82), Vector2(-70, -20), Vector2(-60, 10), Vector2(-30, 26), Vector2(0, 30), Vector2(30, 26), Vector2(60, 10), Vector2(70, -20), Vector2(76, -82)]
const _AFRO: Array[Vector2] = [Vector2(-72, -86), Vector2(-68, -24), Vector2(-56, 14), Vector2(-28, 36), Vector2(0, 40), Vector2(28, 36), Vector2(56, 14), Vector2(68, -24), Vector2(72, -86)]
const _HAIRLINES: Dictionary[SideHairCut.Kind, Array] = {
	SideHairCut.Kind.FRINGE: _FRINGE, SideHairCut.Kind.SWEPT: _SWEPT, SideHairCut.Kind.MATTED: _SPIKY, SideHairCut.Kind.PIXIE: _SPIKY, SideHairCut.Kind.PARTED: _PARTED, SideHairCut.Kind.WOLF: _SWEPT, SideHairCut.Kind.BLUNT: _BLUNT,
	SideHairCut.Kind.CURTAIN: _CURTAIN, SideHairCut.Kind.SIDE_PART: _SIDE_PART, SideHairCut.Kind.QUEUE: _SHAVED_UP, SideHairCut.Kind.CURLY: _CURLY, SideHairCut.Kind.AFRO: _AFRO,
}
## How far a mass of curls stands off the skull, and how wide a curl is.
const _CURLS: Dictionary[SideHairCut.Kind, Vector2] = {SideHairCut.Kind.CURLY: Vector2(1.24, 3.7), SideHairCut.Kind.AFRO: Vector2(1.52, 3.0)}

const _CLOSE: Array[SideLook.Hair] = [SideLook.Hair.CROPPED, SideLook.Hair.SHORT]
const _HANGING: Array[SideLook.Hair] = [SideLook.Hair.LONG, SideLook.Hair.HALF_UP, SideLook.Hair.PONYTAIL]

var _a: AboveSubject
var _s: SideSubject
var _brush: SideBrush
var _view: AboveView
var _place: Transform3D
var _face: SideExpression
var _is_bald: bool
var _is_man: bool
## The hair is one short mass, wider than the skull.
var _is_bob: bool
var _hairdo: SideHairdo
## How the hairdo is cut.
var _cut: SideHairCut.Kind


func _init(subject: AboveSubject) -> void:
	_a = subject
	_s = subject.s
	_brush = subject.brush
	_view = subject.view
	_place = subject.solid.head
	var kind := _s.frame.body.head
	_is_man = kind == SideBody.Head.MAN
	_is_bald = _s.look.hair == SideLook.Hair.SHAVED or _s.look.hair == SideLook.Hair.TUFT
	_hairdo = _s.look.hairdo
	if _hairdo != null:
		_cut = _hairdo.get_kind(SideHead.get_tied_cut(kind), _has_covering_hat())
		_is_bald = _cut == SideHairCut.Kind.BALD
	_is_bob = _s.look.hair == SideLook.Hair.SHORT and not _is_man and kind != SideBody.Head.SCHOLAR


func get_depth() -> float:
	return _view.get_depth(_place * SKULL_AT)


func paint() -> void:
	if not _s.is_plain:
		_face = SideHeads.make(_brush, _s).expression
	var hat := AboveHat.new(_a, self)
	var is_from_chin := is_seen_from_chin()
	hat.paint_under()
	if is_from_chin:
		_paint_back(hat)
	_paint_hairdo(false)
	_paint_pins(false)
	_paint_skin()
	SideMarkPainter.paint_lumps(_brush, _s, get_spots(), false)
	SideMarkPainter.paint_in_skin(_brush, _s, _get_face_lines)
	if not _s.is_plain:
		_paint_face()
	SideMarkPainter.paint_on_skin(_brush, _s, _get_face_lines, PackedVector2Array())
	if _s.look.has_beard or _s.look.has_long_beard:
		_paint_beard()
	SideAccessoryPainter.paint_face(_brush, _s, _get_face_lines)
	if not SideHat.hides_hair(_s.look.hat):
		_paint_hair()
	_paint_hairdo(true)
	_paint_pins(true)
	SideMarkPainter.paint_lumps(_brush, _s, get_spots(), true)
	if not is_from_chin or hat.has_opening():
		hat.paint()


## Of one who lies with the feet to us: the crown is turned away.
func is_seen_from_chin() -> bool:
	const AWAY: float = -0.1
	return -_place.basis.y.normalized().dot(_view.out) < AWAY


# What is on the crown, beyond the face.
func _paint_back(hat: AboveHat) -> void:
	if not _is_bald and not SideHat.hides_hair(_s.look.hat):
		_paint_knots()
		_brush.draw(ball(HAIR_AT, HAIR), _s.colors[SidePalette.HAIR])
	if not hat.has_opening():
		hat.paint()


## A spot round the head: degrees from the nose to the near side, and up.
static func on_ball(turn: Vector2) -> Vector3:
	var round_deg := deg_to_rad(turn.x)
	var up := deg_to_rad(turn.y)
	return Vector3(cos(up) * cos(round_deg), -sin(up), cos(up) * sin(round_deg))


## A ball in the head's space.
func ball(at: Vector3, half: Vector3) -> PackedVector2Array:
	return _view.ball(_place * at, Basis(_place.basis.x * half.x, _place.basis.y * half.y, _place.basis.z * half.z))


func project(point: Vector3) -> Vector2:
	return _view.project(_place * point)


# The way to the eye as the ball with these half axes has it, stretched to a
# round one.
func _get_eye_way(half: Vector3) -> Vector3:
	return Vector3(_place.basis.x.dot(_view.out) / half.x, _place.basis.y.dot(_view.out) / half.y, _place.basis.z.dot(_view.out) / half.z).normalized()


## Spots of a round ball as seen on one with these axes. Those behind it move
## to its edge, and `past` it when that is above 1. Empty: all are behind.
func wrap_round(spots: PackedVector3Array, at: Vector3, half: Vector3, past: float = 1.0) -> PackedVector2Array:
	var eye := _get_eye_way(half)
	var out := PackedVector2Array()
	var middle := project(at)
	var is_seen := false
	for spot: Vector3 in spots:
		var near := spot.dot(eye)
		if near < 0.0:
			spot = (spot - eye * near).normalized()
		else:
			is_seen = true
		var seen := project(at + spot * half)
		out.append(middle + (seen - middle) * past if near < 0.0 else seen)
	return out if is_seen else PackedVector2Array()


## Lines of a face seen from the front (x aside, y down) on the skull.
func wrap_face(lines: PackedVector2Array) -> PackedVector2Array:
	# A level line round a ball seen from above rises at its ends, which looks
	# like anger: let them down again.
	const LEVEL: float = 0.55
	const EYE: float = 4.4
	var tilt := LEVEL * maxf(0.0, _place.basis.x.dot(_view.out))
	var spots := PackedVector3Array()
	for point: Vector2 in lines:
		var y := (point.y + tilt * (absf(point.x) - EYE) - SKULL_AT.y) / SKULL.y
		var z := point.x / SKULL.z
		spots.append(Vector3(sqrt(maxf(0.0, 1.0 - y * y - z * z)), y, z).normalized())
	return wrap_round(spots, SKULL_AT, SKULL)


func _paint_skin() -> void:
	var skull := SideSkull.get_skull(_s.frame.body.head)
	var skin := _s.colors[SidePalette.SKIN]
	var wide := 1.0 + 0.12 * skull.fat + 0.1 * skull.jaw - 0.12 * skull.gaunt
	var jaw := ball(_JAW_AT, Vector3(_JAW.x + skull.fat * 0.5, _JAW.y + skull.fat * 0.7, _JAW.z * wide))
	var head := AboveView.join([ball(SKULL_AT, SKULL), jaw])
	if not SideRace.has_fur(_s.look.race):
		var nose := 1.5 + 0.3 * skull.nose
		_brush.add(_view.limb(_place * Vector3(8.6, -11.4, 0.0), _place * Vector3(10.2 + nose * 0.5, -8.6, 0.0), 0.9, nose * 0.85), skin)
	_brush.add(head, skin)
	_brush.flush(_LINE)
	_a.shade(head, _s.colors[SidePalette.SKIN_DARK], Vector2(2.4, -2.2))
	if not SideHat.hides_hair(_s.look.hat) and not _is_bob and not (_hairdo != null and SideHairCut.get_cut(_cut).covers_ears):
		for side: float in [-1.0, 1.0]:
			if (_place.basis.z * side).dot(_view.out) > 0.1:
				var ear := ball(Vector3(-2.6, -10.2, 9.4 * side), Vector3(2.3, 3.1, 1.3))
				_brush.draw(ear, skin, 2.0)


func _paint_face() -> void:
	_paint_blush()
	_paint_dread()
	for side: float in [-1.0, 1.0]:
		_paint_eye(side)
		_paint_brow(side)
	if SideRace.has_fur(_s.look.race):
		_paint_muzzle()
	elif not _s.look.has_beard or _face.voice > 0.0:
		_paint_mouth()
	if _s.look.race == SideLook.Race.STONE:
		for crack: PackedVector2Array in [PackedVector2Array([Vector2(5, -16.6), Vector2(3, -14.6), Vector2(4, -13)]), PackedVector2Array([Vector2(-6, -5), Vector2(-4, -6), Vector2(-3.6, -8)])]:
			_trim_face(crack, _s.colors[SidePalette.SKIN_DARK], 0.9)


func _trim_face(line: PackedVector2Array, color: Color, width: float) -> void:
	var seen := wrap_face(line)
	if not seen.is_empty():
		_brush.trim(seen, color, width)


func _paint_blush() -> void:
	const FAINT: float = 0.16
	var red := _face.blush if SideRace.has_fur(_s.look.race) else maxf(_face.blush, _s.face.flush)
	for side: float in [-1.0, 1.0]:
		var cheek := wrap_face(SideBrush.ellipse(Vector2(5.4 * side, -7.4), Vector2(2.0, 1.3), 0.0, 10))
		if not cheek.is_empty():
			_brush.fill(cheek, Color(SidePalette.BLUSH, minf(FAINT + 0.5 * red, 0.6)))


func _paint_dread() -> void:
	const LINES: int = 7
	const APART: float = 2.0
	var depth := _s.face.dread
	if depth <= 0.0 or SideRace.has_fur(_s.look.race) or _s.look.race == SideLook.Race.STONE:
		return
	var brow := wrap_face(SideBrush.ellipse(Vector2(0.0, -14.6), Vector2(8.0, 3.8), 0.0, 16))
	if not brow.is_empty():
		_brush.fill(brow, Color(SidePalette.DREAD, 0.45 * depth))
	for index: int in LINES:
		var x := (index - (LINES - 1) / 2.0) * APART
		_trim_face(PackedVector2Array([Vector2(x, -18.0), Vector2(x, -14.0), Vector2(x, -12.0 + 1.6 * (index % 2))]), Color(SidePalette.DREAD_LINE, 0.75 * depth), 0.55)


func _paint_eye(side: float) -> void:
	const AT := Vector2(4.4, -11.0)
	var drop := SideSkull.get_skull(_s.frame.body.head).get_drop(AT.y)
	var at := Vector2(AT.x * side, AT.y + drop)
	var eye := _face.eye
	if _face.is_winking and side > 0.0:
		eye = SideExpression.Eye.HAPPY
	if eye != SideExpression.Eye.OPEN:
		var bend := {SideExpression.Eye.HAPPY: -1.6, SideExpression.Eye.LINE: 0.0, SideExpression.Eye.STRAIN: 0.4, SideExpression.Eye.SQUINT: -0.5}.get(eye, 1.0) as float
		_trim_face(ShapeCanvas.smooth(PackedVector2Array([at + Vector2(-2.3, 0.0), at + Vector2(0.0, bend), at + Vector2(2.3, 0.0)]), 4), SidePalette.INK, 1.3)
		return
	# Lashes hang over the eye, so from above it is mostly their line.
	var tall := 1.75 * clampf(_face.openness, 0.35, 1.4)
	var slant := _face.slant * 0.6 * side
	var white := PackedVector2Array([at + Vector2(-2.3, -0.2 + slant * 0.6), at + Vector2(-1.2, -tall + slant), at + Vector2(1.2, -tall - slant * 0.4), at + Vector2(2.4, -0.3), at + Vector2(1.2, 1.5 - _face.squint), at + Vector2(-1.3, 1.5 - _face.squint)])
	var seen := wrap_face(white)
	if seen.is_empty():
		return
	_brush.fill(seen, SidePalette.EYE_WHITE)
	_brush.canvas.push_clip(seen)
	var iris := wrap_face(SideBrush.ellipse(at + Vector2(_face.gaze.x * 0.7, 0.1 + _face.gaze.y * 0.5), Vector2(1.35, 1.75) * _face.iris, 0.0, 12))
	if not iris.is_empty():
		var tone := _s.colors[SidePalette.IRIS]
		if SideEyes.KINDS.has(_s.face.eyes_id):
			tone = SideEyes.get_colors(_s.face.eyes_id)[SideEyes.MAIN]
		else:
			tone = tone.lerp(SidePalette.INK, 0.45)
		_brush.fill(iris, tone)
	_brush.canvas.pop_clip(1)
	_brush.trim(wrap_face(ShapeCanvas.smooth(white.slice(0, 4), 4)), SidePalette.INK, 1.35)


func _paint_brow(side: float) -> void:
	var drop := SideSkull.get_skull(_s.frame.body.head).get_drop(-14.4)
	var up := -14.7 + drop - _face.lift * 0.6 - _face.skew * 0.6 * side
	var pale := _s.colors[SidePalette.HAIR].get_luminance() > 0.4
	var tone := _s.colors[SidePalette.HAIR] if pale else SidePalette.INK
	_trim_face(PackedVector2Array([Vector2(2.0 * side, up + _face.frown * 0.55), Vector2(4.4 * side, up - 0.8), Vector2(6.8 * side, up + 0.3)]), tone, 1.7 if _is_man else 1.1)


func _paint_mouth() -> void:
	var y := -5.2
	var wide := 1.9 + _face.wide * 0.8
	var gape := 0.0
	if _face.mouth == SideExpression.Mouth.SPEAK:
		gape = 0.5 + 1.6 * _face.voice
	elif _face.mouth in [SideExpression.Mouth.LAUGH, SideExpression.Mouth.WAIL, SideExpression.Mouth.SHOUT, SideExpression.Mouth.GRIN]:
		gape = 1.8 * _face.gape
	elif _face.mouth == SideExpression.Mouth.ROUND:
		gape = 1.5 * _face.gape
		wide = 1.3
	if gape > 0.0:
		var hole := wrap_face(SideBrush.ellipse(Vector2(0.0, y + 0.3), Vector2(wide, gape), 0.0, 12))
		if not hole.is_empty():
			_brush.line(hole, SidePalette.INK, 1.0, true)
			_brush.fill(hole, SidePalette.MOUTH)
		return
	_trim_face(PackedVector2Array([Vector2(-wide, y - _face.bend * 0.7), Vector2(0.0, y), Vector2(wide, y - _face.bend * 0.7)]), SidePalette.INK, 0.95)


func _paint_muzzle() -> void:
	var fur := _s.colors[SidePalette.SKIN].lerp(Color.WHITE, 0.5)
	var root := _place * Vector3(6.0, -6.4, 0.0)
	var tip := _place * Vector3(15.4, -6.2, 0.0)
	if _face.voice > 0.2 or _face.gape > 1.05:
		_brush.draw(_view.limb(root, _place * Vector3(13.4, -2.6, 0.0), 3.4, 2.0), SidePalette.MOUTH)
	_brush.draw(_view.limb(root, tip, 4.6, 2.5), fur)
	_brush.fill(ball(Vector3(17.0, -7.8, 0.0), Vector3(1.5, 1.2, 1.9)), Color("3a2430"))


func _paint_beard() -> void:
	var hair := _s.colors[SidePalette.HAIR]
	var beard := _s.strands[SideStrands.BEARD]
	if beard.size() > 1:
		var points := PackedVector2Array()
		for point: Vector2 in beard:
			points.append(_view.project(_a.solid.lift(point, 0.0) + _get_beard_lead()))
		var wide := func(t: float) -> float: return 3.6 * sin(PI * (0.28 + 0.7 * t)) + 0.3
		_brush.draw(SideBrush.band(points, wide, wide).get_outline(), hair)
	if _is_man or _s.frame.body.head == SideBody.Head.OLD_MAN:
		var high := -9.0 if _is_man else -6.6
		var patch := wrap_face(PackedVector2Array([Vector2(-8.6, high), Vector2(-6.4, -6.2), Vector2(-2.6, -6.6), Vector2(2.6, -6.6), Vector2(6.4, -6.2), Vector2(8.6, high), Vector2(6.8, -3.0), Vector2(0.0, -1.6), Vector2(-6.8, -3.0)]))
		if not patch.is_empty():
			_brush.draw(AboveView.join([patch, ball(Vector3(5.0, -3.4, 0.0), Vector3(4.8, 3.6, 4.6))]) if _is_man else patch, hair, 2.2)


# Seen from before, how far the chin is ahead is lost in the strand.
func _get_beard_lead() -> Vector3:
	return Vector3(0.0, 0.0, 1.0) * 8.0 * _s.frame.sine


## Its places as SideSpots, for what is worn on it.
func get_spots() -> SideSpots:
	var to_viewer := Vector3(_place.basis.x.dot(_view.out), _place.basis.y.dot(_view.out), _place.basis.z.dot(_view.out)) / _place.basis.x.length()
	var spots := SideSpots.new(project, to_viewer, _place.basis.x.length() * _view.get_size(_place * SKULL_AT), SKULL_AT)
	# What lies round the top is seen all round.
	spots.over = -4.0
	return spots


func _paint_pins(is_over: bool) -> void:
	if not _s.look.accessories.is_empty():
		var has_ears := not SideHat.hides_hair(_s.look.hat) and not _is_bob and not (_hairdo != null and SideHairCut.get_cut(_cut).covers_ears)
		SideAccessoryPainter.paint_pins(_brush, _s, get_spots(), is_over, _has_covering_hat(), has_ears, _CURLS[_cut].x if _has_curls() else 1.0)


# From above the front's lines go round the whole face, the profile's are
# not needed.
func _get_face_lines(front: String, _side: String) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	if front == "":
		return out
	var skull := SideSkull.get_skull(_s.frame.body.head)
	# The near side is on the left of a painted front, and ahead of it here.
	var bend := func(point: Vector2) -> Vector2: return skull.bend_front(point) * Vector2(-1.0, 1.0)
	for part: PackedVector2Array in SideOutline.read_bent(front, bend):
		var seen := wrap_face(part)
		if not seen.is_empty():
			out.append(seen)
	return out


func _has_curls() -> bool:
	return _hairdo != null and _CURLS.has(_cut) and not SideHat.hides_hair(_s.look.hat)


func _get_curls() -> PackedVector2Array:
	return SideHairCut.curl_edge(ball(HAIR_AT, HAIR * _CURLS[_cut].x), _CURLS[_cut].y)


func _paint_hairdo(is_over: bool) -> void:
	if _has_curls() and not is_over:
		_brush.draw(_get_curls(), _s.colors[SidePalette.HAIR].lerp(SidePalette.INK, 0.35))
	if _hairdo != null and not _has_covering_hat():
		_hairdo.paint_top(_brush, _s.colors, get_spots(), is_over)
		if not _s.is_plain:
			_hairdo.paint_leaves(_brush, _s.colors, get_spots(), is_over)


func _get_hairline() -> Array[Vector2]:
	if _hairdo != null:
		var line: Array[Vector2] = []
		line.assign(_HAIRLINES.get(_cut, _SWEPT))
		return line
	if _is_bob:
		return _BOB
	if _is_man:
		return _SPIKY if _s.look.hair in _CLOSE else _SWEPT
	match _s.frame.body.head:
		SideBody.Head.WOMAN, SideBody.Head.CHILD:
			return _FRINGE
		SideBody.Head.GAUNT:
			return _SPIKY
	return _SWEPT


func _paint_hair() -> void:
	if _is_bald:
		if _s.look.hair == SideLook.Hair.TUFT:
			_paint_tuft()
		return
	var hair := _s.colors[SidePalette.HAIR]
	var half := HAIR * (Vector3(1.05, 1.06, 1.1) if _is_bob else Vector3.ONE)
	var cap := ball(HAIR_AT, half)
	if _has_curls():
		half = HAIR * _CURLS[_cut].x
		cap = _get_curls()
	if _is_bob:
		cap = AboveView.join([cap, ball(Vector3(-2.6, -8.0, 0.0), Vector3(10.6, 8.0, 11.6))])
	var line := _get_hairline()
	lay_cap(cap, line, HAIR_AT, half, hair)
	if _s.is_plain:
		return
	_paint_gloss(half)
	if not is_seen_from_chin():
		_paint_knots()


## A cap of hair or cloth that leaves the face open inside `line`.
func lay_cap(cap: PackedVector2Array, line: Array[Vector2], at: Vector3, half: Vector3, color: Color) -> void:
	var edges: Array[PackedVector2Array] = []
	var window := open_window(line, at, half, edges)
	if window.is_empty():
		_brush.draw(cap, color)
		return
	_brush.canvas.push_cut(window)
	_brush.draw(cap, color)
	_a.shade(cap, color.lerp(SidePalette.INK, 0.35), Vector2(2.6, -2.4))
	_brush.canvas.pop_clip(1)
	_brush.canvas.push_clip(cap)
	for edge: PackedVector2Array in edges:
		_brush.line(edge, SidePalette.INK, 1.3)
	_brush.canvas.pop_clip(1)


## The part of the face inside `line` that is turned to us, a little past the
## edge of the ball where the line goes behind it. `edges` gets the pieces of
## the line itself.
func open_window(line: Array[Vector2], at: Vector3, half: Vector3, edges: Array[PackedVector2Array]) -> PackedVector2Array:
	const PAST: float = 1.5
	const CHIN := Vector2(0.0, -89.0)
	var eye := _get_eye_way(half)
	var spots := PackedVector3Array()
	for turn: Vector2 in line:
		spots.append(on_ball(turn))
	spots.append(on_ball(CHIN))
	var middle := project(at)
	var window := PackedVector2Array()
	var edge := PackedVector2Array()
	var left := Vector3.ZERO
	var start := 0
	while start < spots.size() and spots[start].dot(eye) < 0.0:
		start += 1
	if start == spots.size():
		return window
	for step: int in spots.size():
		var index := (start + step) % spots.size()
		var from := spots[index]
		var to := spots[(index + 1) % spots.size()]
		var near := from.dot(eye)
		var next := to.dot(eye)
		var is_line := index < line.size() - 1
		if near >= 0.0:
			window.append(project(at + from * half))
			if index < line.size():
				edge.append(window[-1])
			if not is_line and not edge.is_empty():
				edges.append(edge)
				edge = PackedVector2Array()
		if (near >= 0.0) == (next >= 0.0):
			continue
		var cross := from.lerp(to, near / (near - next)).normalized()
		if near >= 0.0:
			left = cross
		else:
			for spot: Vector3 in _go_round(left, cross, eye):
				window.append(middle + (project(at + spot * half) - middle) * PAST)
		if is_line:
			edge.append(project(at + cross * half))
			if near >= 0.0:
				edges.append(edge)
				edge = PackedVector2Array()
	if not edge.is_empty():
		edges.append(edge)
	return window


# Along the edge of the ball, by the way that keeps the face inside.
static func _go_round(from: Vector3, to: Vector3, eye: Vector3) -> PackedVector3Array:
	const STEPS: int = 8
	const FACE := Vector3(1.0, 0.25, 0.0)
	const SHORT: float = 0.8
	var turn := from.signed_angle_to(to, eye)
	if absf(turn) > SHORT and from.rotated(eye, turn / 2.0).dot(FACE) < 0.0:
		turn -= TAU * signf(turn)
	var way := PackedVector3Array()
	for step: int in STEPS + 1:
		way.append(from.rotated(eye, turn * step / STEPS))
	return way


# Light on the crown, and the parting or the way it is combed.
func _paint_gloss(half: Vector3) -> void:
	var light := _s.colors[SidePalette.HAIR_LIGHT]
	for line: Array in [[Vector2(70, 48), Vector2(100, 56), Vector2(130, 48)], [Vector2(64, 32), Vector2(92, 40), Vector2(120, 32)], [Vector2(-60, 60), Vector2(-90, 66), Vector2(-120, 58)], [Vector2(150, 30), Vector2(170, 34), Vector2(190, 30)]]:
		var spots := PackedVector3Array()
		for turn: Vector2 in line:
			spots.append(on_ball(turn))
		var eye := _get_eye_way(half)
		if spots[0].dot(eye) > 0.15 and spots[2].dot(eye) > 0.15:
			_brush.trim(ShapeCanvas.smooth(wrap_round(spots, HAIR_AT, half), 4), light, 1.2)
	if _s.frame.body.head == SideBody.Head.WOMAN and _s.look.hair != SideLook.Hair.BUN and _hairdo == null:
		var parting := PackedVector3Array([on_ball(Vector2(-4, 44)), on_ball(Vector2(-4, 70)), on_ball(Vector2(180, 80))])
		_brush.trim(wrap_round(parting, HAIR_AT, half), _s.colors[SidePalette.HAIR].lerp(SidePalette.INK, 0.5), 1.0)


func _has_covering_hat() -> bool:
	return not SideHat.is_bare_topped(_s.look.hat)


func _paint_knots() -> void:
	if _has_covering_hat():
		return
	if _hairdo != null:
		return
	if _s.look.has_flower:
		_paint_flower(Vector3(2.0, -19.0, 9.6))
	var kind := _s.frame.body.head
	match _s.look.hair:
		SideLook.Hair.BUNS:
			for side: float in [-1.0, 1.0]:
				_paint_knot(Vector3(-2.0, -23.0, 8.4 * side), 4.8, SidePalette.RIBBON)
		SideLook.Hair.BUN:
			_paint_knot(Vector3(-8.0, -24.0, 0.0), 5.2, SidePalette.GOLD)
		SideLook.Hair.PONYTAIL:
			_paint_knot(Vector3(-10.0, -21.0, 0.0), 3.4, SidePalette.RIBBON)
		SideLook.Hair.TOPKNOT, SideLook.Hair.HALF_UP:
			_paint_knot(Vector3(-4.6, -26.0, 0.0), 4.2, SidePalette.GOLD)
		SideLook.Hair.LONG:
			if kind == SideBody.Head.WOMAN:
				_paint_knot(Vector3(-7.6, -23.6, 0.0), 3.9, SidePalette.GOLD)
			elif kind != SideBody.Head.CHILD:
				_paint_knot(Vector3(-4.6, -26.0, 0.0), 4.2, SidePalette.RIBBON)


# Bound at its root, with a pin through it.
func _paint_knot(at: Vector3, radius: float, tie: int) -> void:
	var hair := _s.colors[SidePalette.HAIR]
	_brush.draw(ball(at + Vector3(0.6, 2.4, 0.0), Vector3(radius * 0.78, 1.6, radius * 0.78)), _s.colors[tie], 2.4)
	if tie == SidePalette.GOLD:
		var pin := PackedVector2Array([project(at + Vector3(1.0, 0.8, -radius * 1.8)), project(at + Vector3(-1.0, 0.0, radius * 1.8))])
		_brush.line_around(pin, 1.4, 1.6)
		_brush.trim(pin, _s.colors[SidePalette.GOLD], 1.4)
	var knot := ball(at, Vector3.ONE * radius)
	_brush.draw(knot, hair)
	_brush.canvas.push_clip(knot)
	var middle := project(at)
	_brush.trim(ShapeCanvas.smooth(PackedVector2Array([middle + Vector2(-0.4, -radius * 0.62), middle + Vector2(radius * 0.5, -radius * 0.4), middle + Vector2(radius * 0.62, radius * 0.2)]), 4), _s.colors[SidePalette.HAIR_LIGHT], 1.1)
	_brush.canvas.pop_clip(1)


func _paint_flower(at: Vector3) -> void:
	var middle := project(at)
	for petal: int in 5:
		_brush.add(SideBrush.dot(middle + Vector2.from_angle(TAU * petal / 5.0) * 1.9, 1.5, 10), Color("ff9fb8"))
	_brush.flush(2.0)
	_brush.fill(SideBrush.dot(middle, 1.1, 8), Color("ffe08a"))


# A shaved head with a lock over the brow and one on top.
func _paint_tuft() -> void:
	var hair := _s.colors[SidePalette.HAIR]
	var lock := wrap_round(PackedVector3Array([on_ball(Vector2(-34, 44)), on_ball(Vector2(-26, 24)), on_ball(Vector2(-8, 16)), on_ball(Vector2(12, 14)), on_ball(Vector2(28, 26)), on_ball(Vector2(32, 46)), on_ball(Vector2(0, 58))]), SKULL_AT, SKULL)
	if not lock.is_empty():
		_brush.draw(lock, hair, 2.2)
	if _has_covering_hat():
		return
	_paint_knot(Vector3(-2.0, -24.0, 0.0), 3.2, SidePalette.RIBBON)
	for way: Vector3 in [Vector3(-3.6, -31.0, 2.6), Vector3(1.6, -31.0, 2.0), Vector3(-1.6, -31.0, -3.4)]:
		_brush.add(_view.limb(_place * Vector3(-2.0, -25.0, 0.0), _place * way, 1.7, 0.4), hair)
	_brush.flush(2.2)


## What falls down the back: hair, and the ribbons that tie it.
func paint_fall() -> void:
	_paint_hairdo_falls(func(root: Vector3) -> bool: return root.z == 0.0)
	if _is_bald or SideHat.hides_hair(_s.look.hat) and not _s.has_low_tail:
		return
	if _s.look.hair in _HANGING and _s.strands[SideStrands.HAIR].size() > 1:
		var is_tail := _s.look.hair == SideLook.Hair.PONYTAIL
		var is_woman := _s.frame.body.head == SideBody.Head.WOMAN
		var half := 3.6 if is_tail else (6.2 if is_woman else 4.8)
		var chain := _hang(SideStrands.HAIR, 0.0)
		_paint_mass(chain, half)
	if _s.look.body == SideBodies.Kind.OLD_WOMAN or is_seen_from_chin():
		# She ties her knot with a pin; and one who lies has them under the head.
		return
	for strand: int in [SideStrands.RIBBON_A, SideStrands.RIBBON_B]:
		if _s.strands[strand].size() > 1 and not _s.is_plain:
			var line := _view.project_all(_hang(strand, 2.4 if strand == SideStrands.RIBBON_A else -2.4))
			var wide := func(_t: float) -> float: return 1.5
			_brush.draw(SideBrush.band(line, wide, wide).get_outline(), _s.colors[SidePalette.RIBBON], 2.2)


## Of a hairdo, what falls beside the face: from this side of the head, or
## from behind it.
func paint_side_falls(is_over: bool) -> void:
	const LEAD: float = 2.0
	var spots := get_spots()
	_paint_hairdo_falls(func(root: Vector3) -> bool: return root.z != 0.0 and (spots.get_lead(root) > LEAD) == is_over)


# `is_wanted`: func(root: Vector3) -> bool.
func _paint_hairdo_falls(is_wanted: Callable) -> void:
	var cord := _s.strands[SideStrands.HAIR]
	if _hairdo == null or cord.size() < 2:
		return
	for fall: SideHairdo.Fall in _hairdo.falls:
		if not is_wanted.call(fall.root):
			continue
		var from := _place * fall.get_root(_has_covering_hat()) - _a.solid.lift(cord[0], 0.0)
		var chain := PackedVector3Array()
		for index: int in cord.size():
			var t := float(index) / (cord.size() - 1)
			chain.append(_a.solid.lift(cord[index], 0.0) + from + _a.solid.ahead * fall.ahead * smoothstep(0.0, 0.45, t))
		if fall.kind == SideHairdo.Fall.Kind.MASS:
			_paint_mass(chain, fall.half * 1.45)
		else:
			SideHairdo.paint_fall(_brush, _s.colors, _view.project_all(chain), fall)


# A chain drawn beside the figure, in space. Seen from before or behind it
# hangs from the back of the head, of one who bows down from where that is.
func _hang(strand: int, aside: float) -> PackedVector3Array:
	const BOWED := Vector2(6.0, 14.0)
	const BUN := Vector3(-2.0, -21.0, 8.4)
	var near := _a.solid.at[SideRig.NECK].z
	var bowed := 0.0 if is_seen_from_chin() else smoothstep(BOWED.x, BOWED.y, absf(near))
	var chain := _s.strands[strand]
	var move := Vector3(0.0, 0.0, near * bowed - 9.0 * _s.frame.sine)
	if _s.look.hair == SideLook.Hair.BUNS and bowed > 0.0:
		var bun := _place * Vector3(BUN.x, BUN.y, BUN.z * signf(aside))
		move = move.lerp(bun - _a.solid.lift(chain[0], aside), bowed)
	var points := PackedVector3Array()
	for point: Vector2 in chain:
		points.append(_a.solid.lift(point, aside) + move)
	return points


# As wide as the back of the head above and running out below.
func _paint_mass(chain: PackedVector3Array, half: float) -> void:
	var side := _a.solid.side
	var pieces: Array[PackedVector2Array] = []
	var last := PackedVector2Array()
	for index: int in chain.size():
		var t := float(index) / (chain.size() - 1)
		var wide := half * sin(PI * (0.34 + 0.6 * t)) + 0.5
		var ring := _view.project_all(AboveView.ring(chain[index], side * wide, _a.solid.ahead * minf(wide, 2.6), 10))
		if index > 0:
			pieces.append(AboveView.enclose(last + ring))
		last = ring
	var mass := AboveView.join(pieces)
	var hair := _s.colors[SidePalette.HAIR]
	_brush.draw(mass, hair)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(mass)
	for share: float in [-0.45, 0.35]:
		var line := PackedVector2Array()
		for index: int in range(1, chain.size()):
			line.append(_view.project(chain[index] + side * half * share * (1.0 - 0.6 * index / chain.size()) - _a.solid.ahead * 2.0))
		_brush.trim(SideBrush.curve(line), _s.colors[SidePalette.HAIR_LIGHT], 1.1)
	_brush.canvas.pop_clip(1)
