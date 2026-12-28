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
## Half of a box's top, across and along.
const BOX_HALF := Vector2(12.4, 8.4)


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
func _init(id: StringName, share: float, frame: SideFrame, swing: float, beat: float) -> void:
	const UP_THE_CHEST: float = 0.36
	const USUAL_REACH: float = 29.5
	const BELLY: float = 5.5
	const TALL: float = 25.0
	const STEEP: float = 0.45
	var build := SideHold.get_build(frame.body)
	var first := SideHold.get_hold(id, SideHold.CARRIED, build)
	var last := SideHold.get_hold(id, SideHold.USED, build)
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
	if beat > 0.0 and _is_played(hold):
		_play(beat)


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


## Elbow, wrist, palm and fingertips of an arm from `shoulder` that holds it.
func reach(shoulder: Vector3, side: int, body: SideBody) -> PackedVector3Array:
	const EASE: float = 0.25
	const SLACK: float = 3.0
	var hand := hands[side]
	var palm := SideRig.HAND * body.hand_scale
	var way := Vector3(hand.fingers.x, -hand.fingers.y, hand.fingers.z)
	# The wrist gives half the way between forearm and fingers.
	way = way.lerp((hand.at - shoulder).normalized(), EASE).normalized()
	if hold.shape == SideHold.Shape.PLATE and side == SideRig.FAR:
		_slide_near(hand, shoulder + way * palm, body.upper_arm + body.forearm + SLACK)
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
	match hold.shape:
		SideHold.Shape.ROUND:
			var turn := atan2(right.y, right.x)
			return Transform2D(-turn, root)
		SideHold.Shape.ROD:
			var way := x.normalized() if x.length() > 0.02 else Vector2.RIGHT
			var down := Vector2(-way.y, way.x)
			if down.y < 0.0 and absf(way.x) > 0.3:
				down = -down
			# Its pivot, not its origin, is what is held.
			var middle := _see(project, origin + _step(Vector3(hold.pivot.x, hold.pivot.y, 0.0)))
			var seen := way if hold.has_ends else way * maxf(x.length(), THINNEST)
			return Transform2D(seen, down, middle).translated_local(-hold.pivot)
		SideHold.Shape.BOX:
			return Transform2D(0.0, root)
	if absf(x.x) < THINNEST:
		# Wider, not steeper than a sheet seen on edge looks.
		x.y *= 0.4
		x.x = THINNEST if x.x >= 0.0 else -THINNEST
	return Transform2D(x, y, root)


## Tells its drawing how much of its length and which of its sides is seen.
func show(look: PropLook, sine: float, cosine: float) -> void:
	## As from a little above, so its top is seen.
	const PITCH: float = 0.1
	var view := Vector3(sine, 0.0, cosine)
	look.end = right.dot(view)
	# Hung on strings that lie side by side from its holder's back to front.
	look.spread = maxf(absf(0.92 * cosine + 0.4 * sine), 0.5) if hold.is_hanging else 1.0
	for index: int in 3:
		var way: Vector3 = [right, up, out][index]
		var near := way.x * sine + way.z * cosine
		look.ways[index] = Vector2(way.x * cosine - way.z * sine, near * sin(PITCH) - way.y * cos(PITCH))
		look.nearness[index] = near * cos(PITCH) + way.y * sin(PITCH)
	look.is_turned_away = hold.shape == SideHold.Shape.PLATE and out.dot(view) < 0.0


static func _see(project: Callable, point: Vector3) -> Vector2:
	return project.call(Vector2(point.x, point.y), point.z)


## How far a point is towards us from the thing itself, not from its middle.
func get_depth(point: Vector3, sine: float, cosine: float) -> float:
	var view := Vector3(sine, 0.0, cosine)
	var off := point - origin - _step(Vector3(hold.pivot.x, hold.pivot.y, 0.0))
	off.y = -off.y
	match hold.shape:
		SideHold.Shape.ROD:
			off -= right * off.dot(right)
		SideHold.Shape.BOX:
			# What comes out from under it is before its sides.
			var is_beside := absf(off.dot(right)) > BOX_HALF.x or absf(off.dot(up)) > BOX_HALF.y
			return absf(off.dot(out)) if is_beside else off.dot(out)
		SideHold.Shape.PLATE:
			return off.dot(out) * (1.0 if out.dot(view) >= 0.0 else -1.0)
	return off.dot(view)
