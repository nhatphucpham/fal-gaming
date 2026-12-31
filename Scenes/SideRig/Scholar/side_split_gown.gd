class_name SideSplitGown
extends SideGown
## A gown or tunic slit in the middle, before and behind, as riders and
## fighters wear it: two flaps, each round a leg of its own, that part where
## the legs do. They are the ends of the two halves crossed over the chest:
## the edge of the upper one runs on under the sash, over the other flap.

## Half of a trouser leg at the hip, the knee and the calf.
const _LEG := Vector3(5.4, 4.5, 3.9)
const _TOGETHER: float = 3.0 ## Feet closer than this: one cloth over the other.
const _APART: float = 13.0
const _HALF_HEM: float = 7.2
const _RIPPLE: float = 0.25

var _flaps: Array[SideSkirt] = []
var _slits: Array[bool] = [] ## Of each flap, the slit runs along `first`.


func _init(brush: SideBrush, subject: SideSubject, legs: Array[SideScholarLeg]) -> void:
	super(brush, subject, legs)
	var length := 0.0
	for index: int in range(1, _front_line.size()):
		length += _front_line[index].distance_to(_front_line[index - 1])
	var face := _s.frame.face
	# From the side the leg ahead leads, else the one the waist's front is over.
	var ahead := legs[0].ankle.x - legs[1].ankle.x
	if _wide > 0.3:
		ahead = legs[0].hip.x - legs[1].hip.x
	var first := 0 if ahead * face > 0.0 else 1
	var parted := maxf(smoothstep(_TOGETHER, _APART, absf(legs[0].ankle.x - legs[1].ankle.x)), smoothstep(0.3, 0.65, _wide))
	for index: int in 2:
		_flaps.append(_cut_flap(legs[index], index == first, parted, length))
		_slits.append(index != first or _wide < 0.3)
	area = [_flaps[0].outline, _flaps[1].outline]


func _cut_flap(leg: SideScholarLeg, is_first: bool, parted: float, length: float) -> SideSkirt:
	const MIDDLE: float = 0.46
	const BENT: float = 0.35
	if _wide > 0.5 and _seat == null:
		return _hang_flap(leg, is_first)
	var half := MIDDLE * smoothstep(0.3, 0.9, _wide)
	var front := _front[0] if is_first else _front[0].lerp(_back[0], half)
	var back := _back[0].lerp(_front[0], half) if is_first else _back[0]
	var flap := SideSkirt.new(front, back, _s.frame.face)
	flap.ease_width = lerpf(1.1, 0.5, _wide)
	flap.ripple = _RIPPLE
	var under := Vector2(leg.knee.x, leg.ankle.y)
	for index: int in range(2, _front.size()):
		var share := float(index) / (_front.size() - 1)
		var own := leg.hip.lerp(leg.knee, share * 2.0) if share < 0.5 else leg.knee.lerp(leg.ankle.lerp(under, 0.5), share * 2.0 - 1.0)
		var loose := parted * smoothstep(0.0, 0.3, share)
		flap.add_sway(PackedVector2Array([_front[index] if is_first else _front[index].lerp(own, loose), _back[index].lerp(own, loose) if is_first else _back[index]]))
	if not _s.is_full:
		flap.down = (_s.at[SideRig.PELVIS] - _s.at[SideRig.WAIST]).normalized()
	# Behind a bent knee the cloth hangs and leaves the shin.
	var bend := absf((leg.knee - leg.hip).angle_to(leg.ankle - leg.knee))
	var shin := leg.ankle.lerp(under, 0.8 * smoothstep(BENT, 1.2, bend))
	flap.add_leg(PackedVector2Array([leg.hip, leg.knee, shin]), _LEG)
	if _seat == null:
		# It falls as a flat piece of cloth, not as a trouser leg.
		var low := Vector2(lerpf(leg.knee.x, shin.x, 0.7), (_front[-1].y + _back[-1].y) / 2.0)
		flap.add_sway(PackedVector2Array([low - Vector2(_HALF_HEM, 0.0), low + Vector2(_HALF_HEM, 0.0)]))
	flap.cut(length)
	if _seat == null:
		_open_slit(flap, not is_first, parted)
		var sides: Array[int] = [leg.side]
		var seat := PackedVector2Array() if is_first else SideSeated.get_buttocks(_s, 1.0, AT_REST, _get_hold(sides), sides)
		if not seat.is_empty():
			flap.last = SideSeated.round_out(_s, flap.last, seat)
			flap.outline = SideSeated.get_largest(SideBrush.join([flap.outline, seat]))
	if _seat != null:
		flap.last = _seat.lay(flap.last)
		flap.finish()
		flap.outline = _seat.settle(flap.outline)
	return flap


# On the side of the other leg the cloth stays behind and shows the trousers.
func _open_slit(flap: SideSkirt, is_ahead: bool, parted: float) -> void:
	const SHARE: float = 0.34
	for index: int in range(1, flap.first.size()):
		var more := SHARE * parted * smoothstep(0.1, 0.9, float(index) / (flap.first.size() - 1))
		if is_ahead:
			flap.first[index] = flap.first[index].lerp(flap.last[index], more)
		else:
			flap.last[index] = flap.last[index].lerp(flap.first[index], more)
	flap.finish()


# From front and back: straight down from the sash on the outside, parting
# from the middle on the inside, with the leg in between.
func _hang_flap(leg: SideScholarLeg, is_first: bool) -> SideSkirt:
	const STEPS: int = 24
	const FROM: float = 0.08
	const PART: float = 3.4
	const OVERLAP: float = 0.5
	const UNDER: float = 2.6
	const FALL := Vector2(0.02, 0.72) ## Where the upper edge swings back.
	var flap := SideSkirt.new(_front[0], _back[0], _s.frame.face)
	flap.ripple = _RIPPLE
	var share := 0.5 * smoothstep(0.1, 1.0, _wide)
	var middle := _front[0].lerp(_back[0], share)
	var end := _front[-1].lerp(_back[-1], share)
	var out := signf(_front[0].x - _back[0].x) * (1.0 if is_first else -1.0)
	var tall := (end.y - middle.y) / 50.0
	var step_out := clampf((leg.ankle.x - end.x) * out - 5.0, -3.0, 6.0) * 0.6
	var lap := 0.0 if _s.is_back else _get_lap() - middle.x
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for index: int in STEPS + 1:
		var t := float(index) / STEPS
		var line := _front_line if is_first else _back_line
		var at := t * (line.size() - 1)
		outer.append(line[floori(at)].lerp(line[ceili(at)], fposmod(at, 1.0)))
		var open := smoothstep(FROM, 1.0, t)
		var over := UNDER * -out * (1.0 - smoothstep(0.1, 0.5, t)) if is_first else lap * (1.0 - smoothstep(FALL.x, FALL.y, t))
		if _s.is_back:
			over = 0.0
		inner.append(Vector2(lerpf(middle.x, end.x, t) + over + out * (-OVERLAP * (1.0 - smoothstep(0.0, 0.2, t)) + (PART * tall + step_out) * lerpf(t, open, 0.5) * smoothstep(0.0, FROM * 2.0, t)), outer[-1].y))
	flap.first = outer if is_first else inner
	flap.last = inner if is_first else outer
	flap.finish()
	return flap


# Where the crossed edge of the chest goes under the sash (SideScholarTorso).
func _get_lap() -> float:
	const FULL: float = 4.4
	const AHEAD := Vector2(5.2, -6.0)
	var trunk := _s.frame.trunk
	if _s.is_full:
		return _s.frame.project(trunk.pelvis).x + FULL * _s.frame.face
	return _s.frame.project(trunk.pelvis + AHEAD.rotated(deg_to_rad(_s.v[SidePose.SP]))).x


## Which flap lies under the other.
func get_lower() -> int:
	return _slits.find(false) if _s.is_full and _slits.has(false) else 0


## All of it at once, for those who do not paint the legs in between.
func paint() -> void:
	var lower := get_lower()
	for index: int in [lower, 1 - lower]:
		paint_flap(index, 0.0)


## `deep`: how far behind the other one it is, 0..1.
func paint_flap(index: int, deep: float) -> void:
	var flap := _flaps[index]
	var coat := _s.colors[SidePalette.COAT].lerp(_s.colors[SidePalette.COAT_FAR], deep)
	var dark := _s.colors[SidePalette.COAT_DARK].lerp(SideBrush.INK, deep * 0.16)
	_brush.draw(flap.outline, coat)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(flap.outline)
	_brush.fill(flap.get_shade(0.2, 0.05, 0.3), dark)
	_brush.trim(SideBrush.curve(flap.get_fold(0.45, 7, 24)), dark, 0.8)
	_brush.trim(SideBrush.curve(flap.get_fold(0.68, 13, 24)), dark, 0.7)
	var edge := (flap.first if _slits[index] else flap.last).slice(1)
	var trim := _s.colors[SidePalette.TRIM].lerp(SideBrush.INK, deep * 0.2)
	var thread := _s.colors[SidePalette.TRIM_LIGHT].lerp(coat, deep * 0.5)
	var inward := Vector2(-_s.frame.face if _slits[index] else _s.frame.face, 0.0)
	var is_seated := _seat != null
	_brush.trim(flap.get_hem(0.7), trim, 2.8)
	if not is_seated or _slits[index]:
		_brush.trim(edge, trim, 3.0)
		_brush.trim(SideBrush.shifted(edge, inward * 2.2), thread, 0.5)
	_brush.trim(flap.get_hem(2.9), thread, 0.6)
	_brush.canvas.pop_clip(1)
