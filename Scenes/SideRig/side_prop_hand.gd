class_name SidePropHand
extends RefCounted
## Paints the hands on a prop. Each is a real hand in space: a palm, four
## fingers of two bones and a thumb, so from the side only as much of the
## fingers shows as comes round the thing. What is behind the prop is painted
## before it, the rest after.
## [codeblock]
## SidePropHand.new(brush, subject, SideRig.FAR).paint(SidePropHand.Part.BEHIND)
## [/codeblock]

enum Part { BEHIND, AHEAD }

## Bend of both bones of a finger, in degrees.
const _BENDS: Dictionary[SideHold.Kind, Vector2] = {
	SideHold.Kind.FLAT: Vector2(4, 14), SideHold.Kind.CUP: Vector2(26, 62), SideHold.Kind.FIST: Vector2(62, 150),
	SideHold.Kind.PINCH: Vector2(34, 72), SideHold.Kind.HOOK: Vector2(70, 168), SideHold.Kind.PLUCK: Vector2(36, 78),
}
## How far the thumb goes to the palm's side, how far to its own.
const _THUMBS: Dictionary[SideHold.Kind, Vector2] = {
	SideHold.Kind.FLAT: Vector2(0.15, 0.7), SideHold.Kind.CUP: Vector2(0.75, 0.5), SideHold.Kind.FIST: Vector2(0.95, 0.1),
	SideHold.Kind.PINCH: Vector2(1.0, 0.1), SideHold.Kind.HOOK: Vector2(0.9, 0.1), SideHold.Kind.PLUCK: Vector2(0.8, 0.35),
}
## The fingers from the first to the last: place across the palm, length.
const _FINGERS: Array[Vector2] = [Vector2(2.35, 0.95), Vector2(0.8, 1.05), Vector2(-0.75, 1.0), Vector2(-2.15, 0.8)]
## Hands as large as the ones their dress paints.
const _SIZES: Dictionary[SideBody.Head, float] = {
	SideBody.Head.WOMAN: 0.88, SideBody.Head.MAN: 1.16, SideBody.Head.SCHOLAR: 0.92, SideBody.Head.CHILD: 0.74,
	SideBody.Head.STOUT: 1.1, SideBody.Head.GAUNT: 0.88, SideBody.Head.OLD_MAN: 0.95, SideBody.Head.OLD_WOMAN: 0.88,
}

var _brush: SideBrush
var _s: SideSubject
var _held: SideHeld
var _hand: SideHeld.Hand
var _side: int
var _size: float
var _palm: Vector3
var _thumb_way: Vector3


## Whether the prop, not the dress, says how this hand is drawn.
static func is_mine(s: SideSubject, side: int) -> bool:
	const TAKEN: float = 0.55
	var held := s.frame.held
	return s.carried != null and held != null and held.hands[side] != null and held.hands[side].weight > TAKEN


static func paint_all(brush: SideBrush, s: SideSubject, part: Part, sides: Array) -> void:
	for side: int in sides:
		if is_mine(s, side):
			SidePropHand.new(brush, s, side).paint(part)


func _init(brush: SideBrush, subject: SideSubject, side: int) -> void:
	_brush = brush
	_s = subject
	_side = side
	_held = subject.frame.held
	_hand = _held.hands[side]
	_size = _SIZES[subject.frame.body.head]
	var palm := subject.frame.local[SideRig.HA + side]
	_palm = Vector3(palm.x, palm.y, subject.frame.aside[SideRig.HA + side])
	_thumb_way = _hand.fingers.cross(_hand.palm) * (1.0 if side == SideRig.NEAR else -1.0)


func paint(part: Part) -> void:
	var skin := _s.colors[SidePalette.SKIN]
	if _side == _s.far and not _s.is_full:
		skin = skin.lerp(_s.colors[SidePalette.SKIN_FAR], 0.55)
	var wrist := _s.joint(SideRig.WR, _side)
	var knuckles: Array[Vector3] = []
	var middles: Array[Vector3] = []
	var tips: Array[Vector3] = []
	_bend_fingers(knuckles, middles, tips)
	var is_palm_ahead := _is_ahead(Vector3.ZERO)
	if is_palm_ahead == (part == Part.AHEAD):
		_brush.add(SideBrush.limb(wrist, _see(Vector3.ZERO), 1.85 * _size, 2.1 * _size), skin)
		_brush.add(SideBrush.limb(_see(_thumb_way * 0.9), _see((knuckles[0] + knuckles[1]) / 2.0), 1.9 * _size, 1.5 * _size), skin)
		_brush.add(SideBrush.limb(_see(_thumb_way * -0.7), _see((knuckles[2] + knuckles[3]) / 2.0), 1.9 * _size, 1.4 * _size), skin)
	var shown: Array[int] = []
	for index: int in 4:
		var is_ahead := _is_ahead(middles[index])
		var is_tip_ahead := _is_ahead(tips[index])
		if is_ahead == (part == Part.AHEAD):
			_brush.add(SideBrush.limb(_see(knuckles[index]), _see(middles[index]), 1.15 * _size, 1.08 * _size), skin)
		if is_tip_ahead == (part == Part.AHEAD):
			_brush.add(SideBrush.limb(_see(middles[index]), _see(tips[index]), 1.08 * _size, 0.88 * _size), skin)
			if is_ahead or is_tip_ahead:
				shown.append(index)
	_add_thumb(part, skin)
	_brush.flush(SideBrush.LINE * 1.8)
	if part == Part.AHEAD:
		_part_fingers(shown, knuckles, middles, tips)


# Steps from the middle of the palm.
func _bend_fingers(knuckles: Array[Vector3], middles: Array[Vector3], tips: Array[Vector3]) -> void:
	const FIRST: float = 2.7
	const SECOND: float = 2.5
	var bend := _BENDS[_hand.kind]
	for index: int in 4:
		var more := 0.0
		if _hand.kind == SideHold.Kind.PINCH and index > 0:
			more = 16.0 * index
		elif _hand.kind == SideHold.Kind.PLUCK:
			more = 9.0 * index
		var finger := _FINGERS[index]
		var knuckle := _hand.fingers * (1.7 - 0.12 * absf(index - 1.0)) + _thumb_way * finger.x * 0.86
		var middle := knuckle + _bent(bend.x + more) * FIRST * finger.y
		knuckles.append(knuckle)
		middles.append(middle)
		tips.append(middle + _bent(bend.y + more) * SECOND * finger.y)


func _bent(degrees: float) -> Vector3:
	var angle := deg_to_rad(degrees)
	return _hand.fingers * cos(angle) + _hand.palm * sin(angle)


func _add_thumb(part: Part, skin: Color) -> void:
	var way := _THUMBS[_hand.kind]
	var root := _hand.fingers * -0.7 + _thumb_way * 1.7
	var middle := root + (_thumb_way * (0.5 + way.y) + _hand.fingers * 0.55 + _hand.palm * way.x).normalized() * 2.5
	var tip := middle + (_hand.fingers * 0.85 + _hand.palm * way.x + _thumb_way * (way.y - 0.45)).normalized() * 2.3
	if _is_ahead(root.lerp(middle, 0.6)) == (part == Part.AHEAD):
		_brush.add(SideBrush.limb(_see(root), _see(middle), 1.45 * _size, 1.15 * _size), skin)
	if _is_ahead(tip) == (part == Part.AHEAD):
		_brush.add(SideBrush.limb(_see(middle), _see(tip), 1.15 * _size, 0.92 * _size), skin)


# Lines between fingers that lie side by side for us.
func _part_fingers(shown: Array[int], knuckles: Array[Vector3], middles: Array[Vector3], tips: Array[Vector3]) -> void:
	const CLOSEST: float = 0.75
	for index: int in 3:
		if not (shown.has(index) and shown.has(index + 1)):
			continue
		if _see(middles[index]).distance_to(_see(middles[index + 1])) < CLOSEST * _size:
			continue
		var from := _see((knuckles[index] + knuckles[index + 1]) / 2.0)
		var middle := _see((middles[index] + middles[index + 1]) / 2.0)
		var to := _see((tips[index] + tips[index + 1]) / 2.0)
		var line := PackedVector2Array([from.lerp(middle, 0.55), middle, to]) if _is_ahead(middles[index]) else PackedVector2Array([middle, to])
		_brush.trim(line, SideBrush.INK, 0.5)


func _is_ahead(step: Vector3) -> bool:
	# Where it wants to be: an arm too short does not put it through the thing.
	return _held.get_depth(_hand.at + Vector3(step.x, -step.y, step.z) * _size, _s.frame.sine, _s.frame.cosine) > 0.0


func _get_point(step: Vector3) -> Vector3:
	return _palm + Vector3(step.x, -step.y, step.z) * _size


func _see(step: Vector3) -> Vector2:
	var point := _get_point(step)
	return _s.project.call(Vector2(point.x, point.y), point.z)
