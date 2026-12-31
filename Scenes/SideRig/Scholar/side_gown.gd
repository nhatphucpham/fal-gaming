class_name SideGown
extends RefCounted
## The gown below the sash: front and back edge are strands, joined into one
## sheet of cloth down to the ankles, or to the knees for a tunic. The thigh
## that steps ahead always lifts the cloth with it.

const TUNIC_LINKS: int = 6
const JACKET_LINKS: int = 4
## Of the sash, from the front.
const SASH_HALF: float = 7.4
## How round the buttocks are under the cloth of one who stands.
const AT_REST: float = 0.65
const _HEM: int = 13

## Everything the cloth covers, as one or more outlines.
var area: Array[PackedVector2Array] = []

var _brush: SideBrush
var _s: SideSubject
var _wide: float
var _seat: SideSeated
var _front: PackedVector2Array
var _back: PackedVector2Array
var _front_line: PackedVector2Array
var _back_line: PackedVector2Array
var _pieces: Array[PackedVector2Array] = []


func _init(brush: SideBrush, subject: SideSubject, legs: Array[SideScholarLeg]) -> void:
	_brush = brush
	_s = subject
	_wide = absf(_s.frame.sine)
	_lay_edges()
	_follow_leg(legs)
	_front_line = ShapeCanvas.smooth(_front, 8)
	_back_line = ShapeCanvas.smooth(_back, 8)
	var sheet := _front_line.duplicate()
	sheet.append_array(_get_hem(0.0))
	var back := _back_line.duplicate()
	back.reverse()
	sheet.append_array(back)
	if not _s.is_full:
		_cover_thigh(legs)
	_pieces.append(sheet)
	area = SideBrush.join(_pieces)
	if _seat != null:
		area = [_seat.settle(area[0])]
		_pieces = area
	elif not _s.is_full:
		var seat := SideSeated.get_buttocks(_s, 1.0, AT_REST, _get_hold())
		if not seat.is_empty():
			_back_line = SideSeated.round_out(_s, _back_line, seat)
			_pieces.append(seat)
			area = SideBrush.join(_pieces)


# Strands to edges: wider apart towards the hem, more so seen from the front.
func _lay_edges() -> void:
	var count := TUNIC_LINKS if _s.look.outfit == SideLook.Outfit.TUNIC else _s.strands[SideStrands.TAIL_F].size()
	if _s.look.costume != null and _s.look.costume.cut == SideCostume.Cut.JACKET:
		count = JACKET_LINKS
	var face := _s.frame.face
	var flat := absf(_s.frame.cosine)
	for index: int in count:
		var a := _s.strands[SideStrands.TAIL_F][index]
		var b := _s.strands[SideStrands.TAIL_B][index]
		var t := float(index) / (count - 1)
		var out := Vector2((a.x - b.x) / 2.0 + face * (_wide * (7.4 * _s.frame.body.build.z + (1.6 if _s.is_lead else 5.2) * t) * (1.0 - 0.35 * flat) + 1.7 * t + 1.2 * sin(PI * minf(1.0, t * 2.2)) * flat), (a.y - b.y) / 2.0 * (1.0 - _wide * 0.8))
		var middle := (a + b) / 2.0
		if _s.is_lead:
			out.x -= (a.x - b.x) / 2.0 * 0.45 * _wide
		_front.append(middle + out + Vector2(face * flat * 1.6 * minf(1.0, t * 4.0), 0.0))
		_back.append(middle - out)
	SideSkirt.tuck_in(_front, _back, SASH_HALF * _s.frame.body.build.z * (lerpf(0.84, 1.0, smoothstep(0.7, 0.95, _wide)) if _s.is_lead else 1.0), clampf((_wide - 0.35) / 0.3, 0.0, 1.0) if _s.is_lead else clampf((_wide - 0.7) / 0.3, 0.0, 1.0))
	_front = _soften(_front)
	_back = _soften(_back)
	_seat = SideSeated.of(_s)
	if _seat != null:
		_back = _seat.lay(_back)


# However far the cloth still trails after a turn, a leg thrust out behind
# takes it along.
func _follow_leg(legs: Array[SideScholarLeg]) -> void:
	const HALF_LEG: float = 3.6
	const LOOSE: float = 1.0
	if _s.is_full or _seat != null or _s.look.outfit == SideLook.Outfit.TUNIC or _s.look.costume != null:
		return
	var face := _s.frame.face
	var rear := legs[0] if (legs[0].ankle.x - legs[1].ankle.x) * face < 0.0 else legs[1]
	if rear.knee.y - rear.hip.y < rear.ankle.y - rear.knee.y - 12.0 or rear.knee.y - rear.hip.y < 8.0:
		return
	for index: int in range(1, _back.size()):
		var y := _back[index].y
		var from := rear.hip if y < rear.knee.y else rear.knee
		var to := rear.knee if y < rear.knee.y else rear.ankle
		var x := lerpf(from.x, to.x, clampf((y - from.y) / maxf(to.y - from.y, 1.0), 0.0, 1.0)) - face * HALF_LEG
		_back[index].x -= face * maxf((_back[index].x - x) * face - LOOSE, 0.0) * smoothstep(0.0, 2.0, index)


# Where the cloth comes from under the sash behind, and where it hangs free
# again below the buttocks: further down when the thighs are raised.
func _get_hold(sides: Array[int] = [SideRig.NEAR, SideRig.FAR]) -> PackedVector2Array:
	const FREE := Vector2(0.55, 0.8)
	var bend := 1.0
	for side: int in sides:
		bend = minf(bend, SideSeated.get_bend(_s, side))
	var at := lerpf(FREE.x, FREE.y, bend) * (_back.size() - 1)
	return PackedVector2Array([_back[0], _back[floori(at)].lerp(_back[ceili(at)], fposmod(at, 1.0))])


# Cloth runs softly over a knee.
static func _soften(line: PackedVector2Array) -> PackedVector2Array:
	var out := line
	for _pass: int in 2:
		var before := out.duplicate()
		for index: int in range(1, out.size() - 1):
			out[index] = (before[index - 1] + before[index] * 2.0 + before[index + 1]) / 4.0
	return out


func _cover_thigh(legs: Array[SideScholarLeg]) -> void:
	var face := _s.frame.face
	var lead := legs[0] if (legs[0].knee.x - legs[0].hip.x - legs[1].knee.x + legs[1].hip.x) * face > 0.0 else legs[1]
	if _s.look.outfit == SideLook.Outfit.TUNIC:
		var down := Vector2(0.3, 0.6) if _front.size() > JACKET_LINKS else Vector2(0.05, 0.2)
		_pieces.append(SideBrush.limb(lead.hip.lerp(lead.knee, down.x), lead.hip.lerp(lead.knee, down.y), 5.1, 4.9))
		return
	_pieces.append(SideBrush.limb(lead.hip.lerp(lead.knee, 0.4), lead.knee, 5.0, 4.5))
	var apron := ShapeCanvas.smooth(PackedVector2Array([_front[0], lead.knee + Vector2(5.1 * face, 0.0), _front[-1]]), 8)
	apron.append(_front[-1].lerp(_back[-1], 0.4))
	_pieces.append(apron)


func _get_hem(lift: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for index: int in _HEM:
		var t := float(index) / (_HEM - 1)
		var low := _front[-1].lerp(_back[-1], t)
		var down := (low - _front[-3].lerp(_back[-3], t)).normalized()
		var at := low + down * (1.5 * sin(t * PI) + 0.4 * sin(t * 15.0) - lift)
		out.append(Vector2(at.x, minf(-1.0, at.y)))
	return out


func paint() -> void:
	for piece: PackedVector2Array in _pieces:
		_brush.add(piece, _s.colors[SidePalette.COAT])
	_brush.flush()
	if _s.is_plain:
		return
	for part: PackedVector2Array in area:
		_brush.canvas.push_clip(part)
		_paint_folds()
		if _s.look.costume != null:
			_brush.canvas.pop_clip(1)
			continue
		_brush.trim(_get_hem(0.7 if _s.is_lead else 1.1), _s.colors[SidePalette.TRIM], 2.8 if _s.is_lead else 4.0)
		_brush.trim(_get_hem(2.9 if _s.is_lead else 3.6), _s.colors[SidePalette.TRIM_LIGHT], 0.6)
		_brush.canvas.pop_clip(1)


func _paint_folds() -> void:
	var below := mini(4, _front.size() - 1)
	var is_front_dark := _front[below].x < _back[below].x
	var dark := _front_line if is_front_dark else _back_line
	var lit := _back_line if is_front_dark else _front_line
	var shade := dark.duplicate()
	for index: int in range(dark.size() - 1, -1, -1):
		shade.append(dark[index].lerp(lit[index], 0.16 + 0.1 * index / dark.size() + 0.05 * sin(index * 0.175)))
	_brush.fill(shade, _s.colors[SidePalette.COAT_DARK])
	_paint_fold(lit, dark, 0.2, Vector2(0.22, 0.9), _s.colors[SidePalette.COAT].lerp(_s.colors[SidePalette.COAT_LIGHT], 0.08) if _s.is_lead else _s.colors[SidePalette.COAT_LIGHT], 1.1)
	_paint_fold(lit, dark, 0.62, Vector2(0.35, 0.96), _s.colors[SidePalette.COAT_DARK], 0.9)
	_paint_fold(lit, dark, 0.42, Vector2(0.62, 0.96), _s.colors[SidePalette.COAT_DARK], 0.7)
	if _s.is_back:
		_brush.trim(_get_seam(0.5), _s.colors[SidePalette.COAT_DARK], 0.9)
	elif _s.is_full and _s.look.costume == null:
		if _s.is_lead:
			_brush.trim(_get_seam(0.4), _s.colors[SidePalette.COAT_DARK].darkened(0.25), 0.8)
			_brush.trim(SideBrush.shifted(_get_seam(0.4), Vector2(0.9, 0.0)), _s.colors[SidePalette.TRIM_LIGHT], 0.45)
			return
		_brush.trim(_get_seam(0.56), _s.colors[SidePalette.TRIM], 2.6)
		_brush.trim(_get_seam(0.56), _s.colors[SidePalette.TRIM_LIGHT], 0.6)


func _paint_fold(lit: PackedVector2Array, dark: PackedVector2Array, share: float, span: Vector2, color: Color, width: float) -> void:
	var line := PackedVector2Array()
	for step: int in 5:
		var t := step / 4.0
		var index := roundi(lerpf(span.x, span.y, t) * (lit.size() - 1))
		line.append(lit[index].lerp(dark[index], share + 0.05 * sin(t * 3.0 + share * 9.0)))
	_brush.trim(SideBrush.curve(line), color, width)


# From sash to hem, `share` of the way from front edge to back edge.
func _get_seam(share: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for step: int in 6:
		var index := roundi(step / 5.0 * (_front_line.size() - 1))
		out.append(_front_line[index].lerp(_back_line[index], share))
	return out


func paint_costume(torso: SideScholarTorso) -> void:
	if _s.look.costume != null:
		var cloth := area[0]
		SideCostumePainter.paint(_brush, _s, SideClothChart.on_trunk(_s, torso.outline, 1.7), SideClothChart.on_skirt(_s, cloth, _front_line, _back_line))


## A jade ring on a cord, hanging from the sash over the gown.
func paint_jade() -> void:
	if _s.is_back or _s.look.outfit != SideLook.Outfit.GOWN or _s.look.costume != null:
		return
	var from := _get_place(0.3)
	var ring := _get_place(1.5)
	if _s.is_lead:
		_paint_pendant(from)
		return
	var tassel := SideBrush.limb(_get_place(2.2), _get_place(3.7), 0.8, 1.6)
	_brush.line_around(PackedVector2Array([from, ring]), 1.1, 1.3)
	_brush.line(PackedVector2Array([from, ring]), _s.colors[SidePalette.SASH], 1.1)
	_brush.draw(tassel, _s.colors[SidePalette.SASH])
	_brush.draw(SideBrush.dot(ring + Vector2(0.0, 1.6), 2.3), _s.colors[SidePalette.JADE])
	_brush.fill(SideBrush.dot(ring + Vector2(0.0, 1.6), 0.8), _s.colors[SidePalette.SASH_DARK])


# Smaller: a cord, a flat ring and a tassel of threads.
func _paint_pendant(from: Vector2) -> void:
	var ring := _get_place(1.05)
	var end := _get_place(2.3)
	var down := (end - ring).normalized()
	var out := down.orthogonal()
	var cord := _s.colors[SidePalette.SASH].lerp(_s.colors[SidePalette.TRIM_LIGHT], 0.35)
	_brush.line_around(PackedVector2Array([from, ring]), 0.6, 0.7)
	_brush.line(PackedVector2Array([from, ring]), cord, 0.6)
	var top := ring + down * 1.6
	_brush.draw(PackedVector2Array([top - out * 0.45, top + out * 0.45, end + out * 1.0, end + down * 0.4, end - out * 1.0]), cord, 1.6)
	_brush.trim(PackedVector2Array([top.lerp(end, 0.35), end]), _s.colors[SidePalette.SASH_DARK], 0.4)
	_brush.draw(SideBrush.dot(ring, 1.65), _s.colors[SidePalette.JADE].lerp(_s.colors[SidePalette.COAT], 0.25), 1.8)
	_brush.fill(SideBrush.dot(ring, 0.55), _s.colors[SidePalette.COAT_DARK])


func _get_place(link: float) -> Vector2:
	var index := mini(_front_line.size() - 1, roundi(link / (_front.size() - 1) * (_front_line.size() - 1)))
	return _front_line[index].lerp(_back_line[index], 0.73 if _s.is_full else 0.3)
