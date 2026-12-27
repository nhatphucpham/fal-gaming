class_name BeastPainter
extends RefCounted
## Paints a four-legged animal from a solved frame: far legs and tail, the
## body with neck and head as one outline, markings, then the near legs.
## [codeblock]
## painter.pen.place = place
## painter.paint(frame, coat, tail, clock)
## [/codeblock]

const _BACK_POINTS: int = 22
const _BELLY_POINTS: int = 14
const _FLANK_POINTS: int = 16

var pen := BeastPen.new()

var _legs := BeastLegPainter.new()
var _frame: BeastFrame
var _coat: BeastCoat
var _neck: BeastTube


func _init() -> void:
	_legs.pen = pen


## `paint_tack` paints what the animal wears under its near legs, and may be
## left out.
func paint(frame: BeastFrame, coat: BeastCoat, tail: BeastTail, clock: float, paint_tack: Callable = Callable()) -> void:
	_frame = frame
	_coat = coat
	pen.leave()
	var kind := frame.kind
	_neck = BeastTube.new(frame.neck, kind.neck_radii, 6)
	var body := _get_body()
	var marks := BeastMarks.new(coat, frame, _neck)
	var head := BeastHead.make(kind, coat, frame)
	_legs.paint(frame.legs[BeastFrame.HIND + 1], frame, coat, marks, body)
	_legs.paint(frame.legs[BeastFrame.FORE + 1], frame, coat, marks, body)
	BeastTailPainter.paint(pen, frame, coat, tail, clock)
	pen.enter(frame.head)
	head.paint_back(pen)
	pen.leave()
	_paint_far_blade()
	_paint_body(body, head, marks)
	if kind.has_dewlap:
		BeastMane.paint_dewlap(pen, frame, coat, _neck, clock)
	pen.enter(frame.head)
	for part: PackedVector2Array in head.silhouettes:
		pen.fill(part, coat.base)
	head.paint_front(pen)
	pen.leave()
	if kind.head_id == &"horse" and BeastCoat.has(coat.hair):
		BeastMane.paint_mane(pen, frame, coat, _neck, clock)
	pen.enter(frame.head)
	head.paint_top(pen)
	pen.leave()
	if paint_tack.is_valid():
		paint_tack.call()
	_legs.paint(frame.legs[BeastFrame.HIND], frame, coat, marks, body)
	_legs.paint(frame.legs[BeastFrame.FORE], frame, coat, marks, body)


func get_neck() -> BeastTube:
	return _neck


func _paint_body(body: PackedVector2Array, head: BeastHead, marks: BeastMarks) -> void:
	var line := _frame.kind.line
	pen.ink(body, line)
	pen.ink(_neck.outline, line)
	pen.enter(_frame.head)
	for part: PackedVector2Array in head.silhouettes:
		pen.ink(part, head.line)
	pen.leave()
	pen.fill(body, _coat.base)
	pen.fill(_neck.outline, _coat.base)
	pen.clip(body)
	_shade_body()
	marks.paint_body(pen)
	pen.unclip()


func _shade_body() -> void:
	var has_belly := BeastCoat.has(_coat.belly)
	var ends := PackedVector2Array([_frame.get_low(1.0) + Vector2(30.0, 40.0), _frame.get_low(0.0) + Vector2(-30.0, 40.0)])
	var shade := PackedVector2Array()
	var belly := PackedVector2Array()
	for index: int in _FLANK_POINTS + 1:
		var t := float(index) / _FLANK_POINTS
		shade.append(_frame.on(t, 0.8 if has_belly else 0.72 + 0.06 * sin(t * 9.0)))
		belly.append(_frame.on(t, 0.7 - 0.05 * sin(t * PI)))
	if has_belly:
		pen.fill(belly + ends, _coat.belly)
		pen.fill(_neck.strip(2.2, 0.25), _coat.belly)
		pen.fill(shade + ends, _coat.belly_shade)
		pen.fill(_neck.strip(2.2, 0.75), _coat.belly_shade)
	else:
		pen.fill(shade + ends, _coat.shade)
		pen.fill(_neck.taper(0.4, 2, _neck.size() - 1, 7.0), _coat.shade)
	if BeastCoat.has(_coat.light):
		pen.fill(_get_shine(), _coat.light)


# A strip of light just under the back.
func _get_shine() -> PackedVector2Array:
	const FIRST: int = 2
	const LAST: int = 13
	const HIGH: float = 0.07
	var out := PackedVector2Array()
	for index: int in range(FIRST, LAST + 1):
		out.append(_frame.on(index / 14.0, HIGH))
	for index: int in range(LAST, FIRST - 1, -1):
		out.append(_frame.on(index / 14.0, HIGH + 0.075 * sin(float(index - FIRST) / (LAST - FIRST) * PI)))
	return out


# The far shoulder blade shows behind the back while its leg carries.
func _paint_far_blade() -> void:
	const SEEN: float = 0.4
	if _frame.pose.v[BeastPose.BLADE_B] <= SEEN:
		return
	var points := PackedVector2Array()
	for index: int in 11:
		points.append(_frame.get_far_top(0.56 + 0.04 * index))
	points.append_array([_frame.get_axis(0.98), _frame.get_axis(0.58)])
	pen.shape(BeastCurve.loop(points), _coat.far, _frame.kind.line)


# Back, neck, belly and rump as one closed curve.
func _get_body() -> PackedVector2Array:
	var points := PackedVector2Array()
	var kind := _frame.kind
	for index: int in range(1, _BACK_POINTS + 1):
		points.append(_frame.get_top(float(index) / _BACK_POINTS * kind.neck_from))
	var count := _neck.size()
	var first := 6
	if _frame.pose.v[BeastPose.NECK] < -0.6:
		# Head down: the part of the neck that folds back over the shoulder
		# is left out.
		var t := kind.neck_from + 0.04
		while t <= 0.97:
			points.append(_frame.get_top(t))
			t += 0.04
		while first < count - 4 and _neck.right[first].x < points[-1].x + 1.5 and _neck.right[first].y < 0.0:
			first += 2
	for index: int in range(first, count, 2):
		points.append(_neck.right[index])
	for index: int in range(count - 1, 6, -2):
		points.append(_neck.left[index])
	for index: int in range(_BELLY_POINTS, 0, -1):
		points.append(_frame.get_low(float(index) / _BELLY_POINTS * kind.neck_to))
	points.append_array(_get_rump())
	return BeastCurve.loop(points)


# Round from under the tail down to the back of the thigh.
func _get_rump() -> PackedVector2Array:
	var kind := _frame.kind
	var root := _frame.get_axis(0.0)
	var turn := (_frame.get_axis(0.1) - root).angle()
	var radius := kind.hind.radii[0]
	var hip := kind.hip - kind.rump
	var back := minf(hip.x - 1.08 * radius, -kind.low[0].y * kind.butt)
	var center := hip.x - 0.47 * radius
	var wide := center - back
	var share := kind.neck_from / _BACK_POINTS
	return Transform2D(turn, root) * PackedVector2Array([
		Vector2(center - 0.35 * wide, hip.y + 1.06 * radius), Vector2(center - 0.8 * wide, hip.y + 0.86 * radius), Vector2(back, hip.y + 0.48 * radius), Vector2(back, hip.y - 0.1 * radius),
		Vector2(lerpf(back, kind.get_body_length() * share, 0.3), lerpf(hip.y - 0.17 * radius, -BeastCurve.profile(kind.top, share), 0.62)),
	])
