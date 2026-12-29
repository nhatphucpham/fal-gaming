class_name SideHeld
extends RefCounted
## A prop in a figure's hands at one moment, solved in space: where it is,
## how it lies and how both hands go round it. SideFrame bends the arms to
## it, SideCarried and SidePropHand paint it. Points are those of the
## figure's flat space with z to its near side; ways are x ahead, y up.
## [codeblock]
## var held := SideHeld.new(id, share, frame)
## held.reach(frame, SideRig.NEAR)
## [/codeblock]

## The joints a hand's goal decides.
const ARM: Array[int] = [SideRig.EL, SideRig.WR, SideRig.HA, SideRig.FI]


class Hand:
	extends RefCounted
	var kind: SideHold.Kind
	var at: Vector3
	var fingers: Vector3
	var palm: Vector3
	var elbow: Vector3
	## How much of the arm is the prop's, 0..1.
	var weight: float


var hold: SideHold
## Of the drawing's own origin.
var origin: Vector3
## Ways of the drawing's x, of its up, and out of its face.
var right: Vector3
var up: Vector3
var out: Vector3
var hands: Array[Hand] = [null, null]


## `share` 0: as it is carried, 1: as it is used. `swing` in degrees.
## `is_spare`: only the far hand is free for it. Without a frame it is empty.
func _init(id: StringName, share: float, frame: SideFrame, swing: float, beat: float, is_spare: bool = false) -> void:
	const UP_THE_CHEST: float = 0.36
	const USUAL_REACH: float = 29.5
	const BELLY: float = 5.5
	const TALL: float = 25.0
	const STEEP: float = 0.45
	if frame == null:
		return
	var build := SideHold.get_build(frame.body)
	var first := SideHold.get_hold(id, SideHold.CARRIED, build, is_spare)
	var last := SideHold.get_hold(id, SideHold.USED, build, is_spare)
	hold = last if share > 0.5 else first
	var trunk := frame.trunk
	var body := frame.body
	var size := (body.upper_arm + body.forearm) / USUAL_REACH
	var middle := trunk.waist.lerp(trunk.nape, UP_THE_CHEST)
	var place := first.at.lerp(last.at, share) * Vector3(size, size, 1.0)
	place.x += BELLY * (1.0 - share * 0.5) if body.has_belly else 0.0
	if body.is_harmless:
		# Its face is low and wide: tall things go below and ahead of it.
		# A sheet held by its top hangs below the hands.
		var stands := hold.shape != SideHold.Shape.ROD and hold.shape != SideHold.Shape.BOX and not hold.is_hanging and first.pivot.y > -20.0
		var tall := clampf(PropCatalog.get_row(id).size.y / TALL, 0.0, 1.0) if stands else 0.0
		place += Vector3(4.0, -8.0, 0.0) * tall
	var tilt := deg_to_rad(trunk.lean * 0.6)
	var from_chest := Vector2(place.x, -place.y).rotated(tilt)
	var at := Vector3(middle.x + from_chest.x, middle.y + from_chest.y, place.z)
	var turned := frame.sine * frame.sine
	# Short arms, or a belly in the way: the neck stays steep, within reach.
	var laid := share * (STEEP if _is_played(last) and (body.is_harmless or body.has_belly) else 1.0)
	var axis := first.axis.lerp(last.axis, laid).lerp(first.front_axis.lerp(last.front_axis, laid), turned).normalized()
	axis = Vector3(axis.x * cos(tilt * 0.5) + axis.y * sin(tilt * 0.5), axis.y * cos(tilt * 0.5) - axis.x * sin(tilt * 0.5), axis.z).normalized()
	_lay(axis, first.facing.lerp(last.facing, share), absf(frame.sine), swing)
	var pivot := first.pivot.lerp(last.pivot, share)
	origin = at - _step(Vector3(pivot.x, pivot.y, 0.0))
	for side: int in 2:
		hands[side] = _hold_with(first.hands[side], last.hands[side], share, side, body.hand_scale)
	if is_spare:
		_change_sides()
	elif beat > 0.0 and _is_played(hold):
		_play(beat)


# Holds are written for the near hand: this is their mirror image.
func _change_sides() -> void:
	const OVER := Vector3(1, 1, -1)
	origin *= OVER
	right *= OVER
	up *= OVER
	out *= OVER
	if hold.shape == SideHold.Shape.PLATE or hold.shape == SideHold.Shape.BOX:
		# What is written on it still reads from left to right.
		right = -right
	var hand := hands[SideRig.NEAR]
	hand.at *= OVER
	hand.fingers *= OVER
	hand.palm *= OVER
	hand.elbow *= OVER
	hands = [null, hand]


static func _is_played(how: SideHold) -> bool:
	return how.hands[SideRig.NEAR] != null and how.hands[SideRig.NEAR].kind == SideHold.Kind.PLUCK


func _lay(axis: Vector3, facing: Vector2, turned: float, swing: float) -> void:
	match hold.shape:
		SideHold.Shape.ROUND:
			var way := deg_to_rad(swing)
			right = Vector3(cos(way), -sin(way), 0.0)
			up = Vector3(sin(way), cos(way), 0.0)
			out = Vector3(0, 0, 1)
		SideHold.Shape.ROD:
			right = axis
			out = (Vector3(0, 0, 1) - axis * axis.z).normalized()
			up = out.cross(right)
		SideHold.Shape.PLATE:
			var aside := deg_to_rad(lerpf(facing.x, facing.y, turned))
			var face := Vector3(cos(aside), 0.0, sin(aside))
			up = axis
			out = (face - axis * axis.dot(face)).normalized()
			right = up.cross(out)
		SideHold.Shape.BOX:
			up = axis
			out = (Vector3(0, 1, 0) - axis * axis.y).normalized()
			right = up.cross(out)


# From the drawing's space, y down, to a step in the flat space, y down too.
func _step(point: Vector3) -> Vector3:
	var way := right * point.x - up * point.y + out * point.z
	return Vector3(way.x, -way.y, way.z)


func _hold_with(first: SideHold.Hand, last: SideHold.Hand, share: float, side: int, size: float) -> Hand:
	if first == null and last == null:
		return null
	var hand := Hand.new()
	hand.weight = 1.0
	if first == null:
		hand.weight = smoothstep(0.0, 1.0, share)
		first = last
	elif last == null:
		hand.weight = smoothstep(1.0, 0.0, share)
		last = first
	hand.kind = last.kind if share > 0.5 else first.kind
	hand.fingers = _turn(first, first.fingers).lerp(_turn(last, last.fingers), share).normalized()
	var palm := _turn(first, first.palm).lerp(_turn(last, last.palm), share)
	hand.palm = (palm - hand.fingers * palm.dot(hand.fingers)).normalized()
	var gap := lerpf(first.gap, last.gap, share) + 0.9 * size
	hand.at = origin + _step(first.at.lerp(last.at, share)) - Vector3(hand.palm.x, -hand.palm.y, hand.palm.z) * gap
	hand.elbow = first.elbow.lerp(last.elbow, share)
	if side == SideRig.FAR:
		hand.elbow.z *= -1.0
	return hand


func _turn(hand: SideHold.Hand, way: Vector3) -> Vector3:
	return right * way.x + up * way.y + out * way.z if hand.is_own else way


# The near hand strikes the strings, the far one goes up and down the neck.
func _play(beat: float) -> void:
	const STRUM: float = 1.7
	const SLIDE: float = 3.6
	var strum := _step(Vector3(sin(beat * 9.0) * STRUM, 0.0, 0.0))
	hands[SideRig.NEAR].at += strum
	var note := floorf(beat * 1.5)
	var place := lerpf(sin(note * 2.4), sin((note + 1.0) * 2.4), smoothstep(0.7, 1.0, beat * 1.5 - note))
	hands[SideRig.FAR].at += _step(Vector3(0.0, place * SLIDE, 0.0))


## Brings the whole thing so near that both hands get to their places on it.
## A hand on its way to it or off it has as much of a say as it has of it.
func come_within_reach(shoulders: PackedVector3Array, body: SideBody) -> void:
	var weights := Vector2(hands[0].weight if hands[0] != null else 0.0, hands[1].weight if hands[1] != null else 0.0)
	var lesser := SideRig.NEAR if weights[SideRig.NEAR] < weights[SideRig.FAR] else SideRig.FAR
	var share := weights[lesser] / maxf(weights[1 - lesser], 0.0001)
	var sides: Array[int] = [1 - lesser]
	var alone := _find_reach(shoulders, body, sides) if share < 1.0 and weights[1 - lesser] > 0.0 else Vector3.ZERO
	if share <= 0.0:
		shift(alone)
		return
	sides.append(lesser)
	shift(alone.lerp(_find_reach(shoulders, body, sides), share))


# How far it has to come for the hands of these sides.
func _find_reach(shoulders: PackedVector3Array, body: SideBody, sides: Array[int]) -> Vector3:
	const ROUNDS: int = 12
	const CLOSE_ENOUGH: float = 0.15
	const FARTHEST: float = 24.0
	var gone := Vector3.ZERO
	for _round: int in ROUNDS:
		var step := Vector3.ZERO
		for side: int in sides:
			var hand := hands[side]
			if hold.shape == SideHold.Shape.PLATE and side == SideRig.FAR and sides.size() > 1:
				_slide_near(hand, shoulders[side] + _get_way(hand, shoulders[side]) * SideRig.HAND * body.hand_scale, body.upper_arm + body.forearm)
			step += _get_miss(shoulders[side], side, body)
		if step.length() < CLOSE_ENOUGH or (gone + step).length() > FARTHEST:
			break
		gone += step
		shift(step)
	shift(-gone)
	return gone


# From where a hand should be to where the arm gets it.
func _get_miss(shoulder: Vector3, side: int, body: SideBody) -> Vector3:
	return reach(shoulder, side, body)[2] - hands[side].at


# The way of the hand; the wrist gives half the way between forearm and
# fingers.
func _get_way(hand: Hand, shoulder: Vector3) -> Vector3:
	const EASE: float = 0.25
	var way := Vector3(hand.fingers.x, -hand.fingers.y, hand.fingers.z)
	return way.lerp((hand.at - shoulder).normalized(), EASE).normalized()


## Elbow, wrist, palm and fingertips of an arm from `shoulder` that holds it.
func reach(shoulder: Vector3, side: int, body: SideBody) -> PackedVector3Array:
	var hand := hands[side]
	var palm := SideRig.HAND * body.hand_scale
	var way := _get_way(hand, shoulder)
	var wrist := hand.at - way * palm
	var step := wrist - shoulder
	var far := clampf(step.length(), absf(body.upper_arm - body.forearm) + 1.0, body.upper_arm + body.forearm - 0.05)
	var line := step.normalized()
	wrist = shoulder + line * far
	var share := (body.upper_arm * body.upper_arm - body.forearm * body.forearm + far * far) / (2.0 * far)
	var pole := Vector3(hand.elbow.x, -hand.elbow.y, hand.elbow.z)
	pole = (pole - line * pole.dot(line)).normalized()
	var elbow := shoulder + line * share + pole * sqrt(maxf(body.upper_arm * body.upper_arm - share * share, 0.0))
	var held := wrist + way * palm
	return PackedVector3Array([elbow, wrist, held, held + way * SideRig.FINGERS * body.hand_scale])


# A short arm takes the neck further down.
func _slide_near(hand: Hand, from: Vector3, length: float) -> void:
	const MOST: float = 18.0
	const STEP: float = 1.0
	var down := Vector3(-up.x, up.y, -up.z) * STEP
	var gone := 0.0
	while gone < MOST and hand.at.distance_to(from) > length and (hand.at + down).distance_to(from) < hand.at.distance_to(from):
		hand.at += down
		gone += STEP


## From the drawing's space to the picture, seen through `project`.
func get_place(project: Callable) -> Transform2D:
	const THINNEST: float = 0.34
	var root := _see(project, origin)
	var x := _see(project, origin + Vector3(right.x, -right.y, right.z) * 10.0) - root
	x /= 10.0
	var y := _see(project, origin + Vector3(-up.x, up.y, -up.z) * 10.0) - root
	y /= 10.0
	var size := _get_size(project)
	match hold.shape:
		SideHold.Shape.ROUND:
			var turn := atan2(right.y, right.x)
			return Transform2D(-turn, root).scaled_local(Vector2(size, size))
		SideHold.Shape.ROD:
			var way := x.normalized() if x.length() > 0.02 else Vector2.RIGHT
			var down := Vector2(-way.y, way.x)
			if down.y < 0.0 and absf(way.x) > 0.3:
				down = -down
			# Its pivot, not its origin, is what is held.
			var middle := _see(project, origin + _step(Vector3(hold.pivot.x, hold.pivot.y, 0.0)))
			var seen := way * (size if hold.has_ends else maxf(x.length(), THINNEST))
			return Transform2D(seen, down * size, middle).translated_local(-hold.pivot)
		SideHold.Shape.BOX:
			return Transform2D(0.0, root)
	var is_level := is_equal_approx(_see(project, origin + Vector3(0, 0, 10)).y, root.y)
	if is_level and absf(x.x) < THINNEST:
		# Wider, not steeper than a sheet seen on edge looks.
		x.y *= 0.4
		x.x = THINNEST if x.x >= 0.0 else -THINNEST
	elif not is_level and absf(x.cross(y)) < THINNEST * maxf(x.length(), y.length()) * 0.9:
		# On edge from above too: its shorter way still shows a little.
		if x.length() < y.length():
			x = _widen(x, y.normalized(), THINNEST)
		else:
			y = _widen(y, x.normalized(), THINNEST)
	return Transform2D(x, y, root)


static func _widen(way: Vector2, along: Vector2, least: float) -> Vector2:
	var aside := along.orthogonal()
	var off := way.dot(aside)
	return along * way.dot(along) + aside * (least if off >= 0.0 else -least)


# How large a thing there is shown: from above the higher is the larger.
func _get_size(project: Callable) -> float:
	const STEP: float = 10.0
	var root := _see(project, origin).x
	return Vector3(_see(project, origin + Vector3(STEP, 0, 0)).x - root, _see(project, origin + Vector3(0, STEP, 0)).x - root, _see(project, origin + Vector3(0, 0, STEP)).x - root).length() / STEP


## Tells its drawing how much of its length and which of its sides is seen.
func show(look: PropLook, s: SideSubject) -> void:
	## As from a little above, so its top is seen.
	const PITCH: float = 0.1
	var sine := s.frame.sine
	var cosine := s.frame.cosine
	look.end = right.dot(s.eye)
	look.tilt = s.eye.y
	# Hung on strings that lie side by side from its holder's back to front.
	look.spread = maxf(absf(0.92 * cosine + 0.4 * sine), 0.5) if hold.is_hanging else 1.0
	for index: int in 3:
		var way: Vector3 = [right, up, out][index]
		var near := way.x * sine + way.z * cosine
		look.ways[index] = Vector2(way.x * cosine - way.z * sine, near * sin(PITCH) - way.y * cos(PITCH))
		look.nearness[index] = near * cos(PITCH) + way.y * sin(PITCH)
		if s.is_above:
			look.ways[index] = (_see(s.project, origin + Vector3(way.x, -way.y, way.z) * 10.0) - _see(s.project, origin)) / 10.0
			look.nearness[index] = way.dot(s.eye)
	look.is_turned_away = hold.shape == SideHold.Shape.PLATE and out.dot(s.eye) < 0.0


## Goes along with the hand that has it while an arm does something else.
func shift(by: Vector3) -> void:
	origin += by
	for hand: Hand in hands:
		if hand != null:
			hand.at += by


## On its way from how it was held, `share` 0..1 there.
func come_from(before: SideHeld, share: float) -> void:
	const HAS_IT: float = 0.15
	const LETS_GO: float = 0.75
	shift((before.origin - origin) * (1.0 - share))
	for side: int in 2:
		var had_it := before.hands[side] != null and before.hands[side].weight > 0.0
		var has_it := hands[side] != null and hands[side].weight > 0.0
		if has_it and not had_it:
			hands[side].weight *= smoothstep(0.0, HAS_IT, share)
		elif had_it and not has_it:
			# The hand that gives it over is on it until the other one has it.
			hands[side] = before.hands[side]
			hands[side].at += origin - before.origin
			hands[side].weight *= 1.0 - smoothstep(LETS_GO, 1.0, share)
	right = before.right.lerp(right, share).normalized()
	up = before.up.lerp(up, share)
	up = (up - right * up.dot(right)).normalized()
	out = before.out.lerp(out, share).normalized()


## As it is now, but in the ground's space: it stays there while the figure
## goes down. Its hands are left out.
func copy_on_ground(frame: SideFrame) -> SideHeld:
	var other := SideHeld.new(&"", 0.0, null, 0.0, 0.0)
	other.hold = hold
	other.origin = frame.to_ground(origin)
	other._set_ways(right, up, out, -frame.rotation)
	return other


## On the ground before the figure, or on its way there from `before`, where
## it was let go; `share` 0..1 of the time that takes.
func fall_from(before: SideHeld, share: float, frame: SideFrame) -> void:
	const AHEAD: float = 7.0
	const LOWER: float = 3.5
	const NEARER: float = 15.0
	const FLAT: float = 0.8
	const THICKNESS: float = 4.0
	if before == null:
		return
	var turned := smoothstep(0.0, 1.0, share)
	hold = before.hold
	match hold.shape:
		SideHold.Shape.ROUND, SideHold.Shape.ROD:
			_set_ways(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1), 0.0)
		SideHold.Shape.PLATE:
			var face := Vector3(0, FLAT, sqrt(1.0 - FLAT * FLAT))
			_set_ways(Vector3(1, 0, 0).cross(face), Vector3(1, 0, 0), face, 0.0)
		SideHold.Shape.BOX:
			_set_ways(Vector3(-1, 0, 0).cross(Vector3(0, 1, 0)), Vector3(-1, 0, 0), Vector3(0, 1, 0), 0.0)
	var pivot := Vector3(hold.pivot.x, hold.pivot.y, 0.0)
	var there := Vector3((before.origin + before._step(pivot)).x + AHEAD, LOWER, NEARER)
	if hold.shape != SideHold.Shape.ROUND:
		there.y -= THICKNESS
	if hold.shape == SideHold.Shape.PLATE:
		there -= _step(pivot)
	var start := before.origin
	origin = Vector3(lerpf(start.x, there.x, turned), lerpf(start.y, there.y, share * share), lerpf(start.z, there.z, turned))
	origin = frame.from_ground(origin)
	var x := before.right.lerp(right, turned).normalized()
	var y := before.up.lerp(up, turned)
	y = (y - x * y.dot(x)).normalized()
	var z := before.out.lerp(out, turned)
	_set_ways(x, y, (z - x * z.dot(x) - y * z.dot(y)).normalized(), frame.rotation)


# What stands on its foot is drawn upright however the figure lies.
func _set_ways(x: Vector3, y: Vector3, z: Vector3, turn: float) -> void:
	var is_turned := hold.shape == SideHold.Shape.ROD or hold.shape == SideHold.Shape.PLATE
	var way := Basis(Vector3(0, 0, 1), turn if is_turned else 0.0)
	right = way * x
	up = way * y
	out = way * z


## Whether the body is between it and us.
func is_behind(s: SideSubject) -> bool:
	const PAST_THE_MIDDLE: float = 2.0
	var middle := origin + _step(Vector3(hold.pivot.x, hold.pivot.y, 0.0))
	return hands[SideRig.NEAR] == null and middle.x * s.eye.x + middle.z * s.eye.z < -PAST_THE_MIDDLE


static func _see(project: Callable, point: Vector3) -> Vector2:
	return project.call(Vector2(point.x, point.y), point.z)


## Whether it hides what is at that point from who looks down on it.
func is_over(point: Vector3, view: Vector3) -> bool:
	if hold.shape != SideHold.Shape.BOX:
		return get_depth(point, view) <= 0.0
	var off := point - origin
	return Vector3(off.x, -off.y, off.z).dot(out) * signf(out.dot(view)) <= 0.0


## How far a point is towards us from the thing itself, not from its middle.
func get_depth(point: Vector3, view: Vector3) -> float:
	var off := point - origin - _step(Vector3(hold.pivot.x, hold.pivot.y, 0.0))
	off.y = -off.y
	match hold.shape:
		SideHold.Shape.ROD:
			off -= right * off.dot(right)
		SideHold.Shape.BOX:
			# What comes out from under it is before its sides.
			var is_beside := absf(off.dot(right)) > hold.half.x or absf(off.dot(up)) > hold.half.y
			return absf(off.dot(out)) if is_beside else off.dot(out)
		SideHold.Shape.PLATE:
			return off.dot(out) * (1.0 if out.dot(view) >= 0.0 else -1.0)
	return off.dot(view)
