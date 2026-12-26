class_name SideToys
extends RefCounted
## What a figure plays with in its near hand, by the pose's PROP: a stick to
## draw in the dust and a pinwheel; and the flower the stick has drawn. The
## stick goes under the hand, the pinwheel's sails over everything.

const STICK: float = 1.0
const PINWHEEL: float = 2.0

const _WOOD := Color("a8683f")
const _BAMBOO := Color("d9a35c")
const _SAILS: Array[Color] = [Color("f0563f"), Color("ffcf4d")]
const _DUST := Color("fff4dd")
const _DUST_SHADE := Color(0.23, 0.12, 0.22, 0.35)
const _LINE: float = 2.5

static var _flower: Array[PackedVector2Array] = []


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var toy := s.v[SidePose.PROP]
	if toy > 0.0:
		brush.draw(SideBrush.limb(_get_point(s, 180.0, 2.5), _get_tip(s), 0.9 if toy == STICK else 0.7, 0.6), _WOOD if toy == STICK else _BAMBOO, _LINE)


static func paint_sails(brush: SideBrush, s: SideSubject) -> void:
	if s.v[SidePose.PROP] != PINWHEEL:
		return
	var at := _get_tip(s)
	var turn := deg_to_rad(s.v[SidePose.WHIRL])
	for index: int in 4:
		var sail := Transform2D(turn + index * PI / 2.0, at) * SideOutline.read_shape("M0 0Q1.6-6.4 8-7.4Q7.4-2.4 0 0Z")
		brush.draw(sail, _SAILS[index % 2], 1.8)
	brush.draw(SideBrush.dot(at, 1.3), SidePalette.EYE_WHITE, 0.9)


## The drawing on the ground, as far as it has come.
static func paint_sketch(brush: SideBrush, s: SideSubject) -> void:
	var share := s.v[SidePose.SKETCH]
	if share <= 0.0 or s.is_plain:
		return
	if _flower.is_empty():
		_flower = _draw_flower()
	var left := 0
	for line: PackedVector2Array in _flower:
		left += line.size()
	left = roundi(left * share)
	# Drawn where the hand of this body reaches the ground.
	var place := Transform2D().scaled(Vector2.ONE * s.frame.body.way_scale / SideChild.LEG_SCALE)
	for line: PackedVector2Array in _flower:
		var shown := place * line.slice(0, left)
		left -= shown.size()
		if shown.size() > 1:
			brush.trim(SideBrush.shifted(shown, Vector2(0.0, 0.6)), _DUST_SHADE, 1.5)
			brush.trim(shown, _DUST, 1.1)


static func _get_tip(s: SideSubject) -> Vector2:
	return _get_point(s, 0.0, 15.0 * s.frame.body.hand_scale / SideChild.HAND_SCALE if s.v[SidePose.PROP] == STICK else 13.0)


# A point `length` from the hand, `turned` degrees from the way it holds the toy.
static func _get_point(s: SideSubject, turned: float, length: float) -> Vector2:
	var angle := s.v[SidePose.L] + s.v[SidePose.W] * 0.5 + s.v[SidePose.GRIP]
	return s.frame.project(s.frame.local[SideRig.HA] + SideRig.dir(angle + turned, length), s.frame.body.depth[SideRig.HA])


# Lying flat before the child: heart, six petals, stem and leaf. The hand of
# clip.child_draw follows these very points.
static func _draw_flower() -> Array[PackedVector2Array]:
	var heart := PackedVector2Array()
	for index: int in 21:
		heart.append(Vector2(cos(index * 0.314) * 2.2, sin(index * 0.314) * 2.4))
	var petals := PackedVector2Array()
	for index: int in 109:
		var angle := TAU * index / 108.0
		petals.append(Vector2.from_angle(angle) * (3.4 + 4.6 * absf(sin(angle * 3.0))))
	var stem := PackedVector2Array()
	for index: int in 23:
		stem.append(Vector2(-7.4 - index * 0.5, 3.0 + sin(index * 0.16) * 3.4))
	var leaf := PackedVector2Array()
	for index: int in 19:
		var angle := TAU * index / 18.0
		leaf.append(Vector2(-14.6 + sin(angle) * 1.4 + cos(angle), 9.16 - 2.16 * cos(angle) + sin(angle)))
	var on_ground := Transform2D(0.0, Vector2(1.2, 0.62), 0.0, Vector2(27.0, 7.6))
	var out: Array[PackedVector2Array] = []
	for line: PackedVector2Array in [heart, petals, stem, leaf]:
		out.append(on_ground * line)
	return out
