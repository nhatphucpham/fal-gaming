class_name SideFront
extends RefCounted
## Where the hands of a pose are sideways, seen from the front. Clips are
## written from the side and say only how far ahead and how high a hand is.
## What is not ahead of the body must be beside it; a hand that is may lie
## before the chest, on the belly, at the mouth or in the other hand.
## [codeblock]
## var front := SideFront.new(frame)
## var out := front.get_aside(SideRig.HA, side, body.wide[SideRig.HA + side])
## [/codeblock]

## Hands this near to each other hold each other or are folded.
const _TOGETHER := Vector2(7.0, 13.0)
## How far a joint of the arm follows its hand.
const _FOLLOWS: Dictionary[int, float] = {SideRig.EL: 0.12, SideRig.WR: 0.82, SideRig.HA: 1.0, SideRig.FI: 1.1}
## A hand at the face lies aslant: how far its fingers go on past the palm.
const _ASLANT: float = 2.6
## From the middle: hands that meet, a hand at the mouth, one cupped before it
## to call, and one on the heart.
const _MET: float = 2.2
const _ON_FACE: float = 3.2
const _CUPPED: float = 5.6
const _ON_CHEST: float = 2.6
## Of the shoulder's width: a hand held out ahead, one resting on a thigh, and
## a straight arm that points at us, turned out enough to be seen.
const _HELD_OUT: float = 0.8
const _ON_LAP: float = 0.7
const _STRAIGHT: float = 1.7
## Half as wide as a head, with the hand on it.
const _BESIDE_HEAD: float = 9.6
const _CLEAR_OF_HEAD: float = 4.0

## By side: how far the rule counts, and where the hand is.
var _share := Vector2.ZERO
var _place := Vector2.ZERO
var _over_face := Vector2.ZERO
var _aslant := Vector2.ZERO
var _waving := Vector2.ZERO


func _init(frame: SideFrame) -> void:
	var v := frame.pose.v
	if v[SidePose.SHIELD] > 0.0 or v[SidePose.FEM] > 0.0 or v[SidePose.SWING] > 0.0:
		return
	var is_on_shaft := v[SidePose.HOLD] > 0.0 and v[SidePose.LOOSE] <= 0.0
	if is_on_shaft and v[SidePose.TWO] > 0.5:
		return
	var ahead := Vector2(_get_ahead(frame, SideRig.NEAR), _get_ahead(frame, SideRig.FAR))
	var apart := frame.local[SideRig.HA].distance_to(frame.local[SideRig.HA_B])
	var met := (1.0 - smoothstep(_TOGETHER.x, _TOGETHER.y, apart)) * minf(ahead.x, ahead.y)
	met *= 1.0 - minf(_get_on_lap(frame, SideRig.NEAR), _get_on_lap(frame, SideRig.FAR))
	var heads: Array[Vector3] = [_get_on_head(frame, SideRig.NEAR), _get_on_head(frame, SideRig.FAR)]
	for side: int in 2:
		if is_on_shaft and side == SideRig.NEAR:
			continue
		var head := heads[side]
		# One arm stretched up waves; it takes two to clutch the head.
		_waving[side] = _get_waving(frame, side) * (1.0 - heads[1 - side].x)
		head.x *= 1.0 - _waving[side]
		head.y *= 1.0 - head.z * heads[1 - side].x * (1.0 - met)
		_place_hand(frame, side, ahead[side], met, head)
		# Such a clip is drawn from the front and says itself where they are.
		var is_said := smoothstep(0.0, 0.5, v[SidePose.IN + side])
		_share[side] *= 1.0 - is_said
		_over_face[side] *= 1.0 - is_said
		_aslant[side] *= 1.0 - is_said


func get_aside(joint: int, side: int, wide: float) -> float:
	var way := 1.0 if side == SideRig.NEAR else -1.0
	var out := _place[side]
	if joint == SideRig.FI:
		out -= _ASLANT * _aslant[side]
	if joint == SideRig.EL:
		out = lerpf(out, wide * way + (out - wide * way) * 4.0, _waving[side])
	return lerpf(wide, way * out, _share[side] * _FOLLOWS.get(joint, 0.0))


## How far the hand is before the face or beside the head, 0..1.
func get_over_face(side: int) -> float:
	return _over_face[side]


func _place_hand(frame: SideFrame, side: int, ahead: float, met: float, head: Vector3) -> void:
	var body := frame.body
	var shoulder := absf(body.wide[SideRig.SH + side])
	var out := shoulder * _HELD_OUT
	var hand := frame.local[SideRig.HA + side]
	# On the heart, on the belly: close to the body, not held out.
	var reach := (hand - frame.local[SideRig.SH + side]).length() / body.get_reach()
	out = lerpf(_ON_CHEST, out, smoothstep(0.35, 0.62, reach))
	out = lerpf(out, _MET, met)
	out = lerpf(out, shoulder * _ON_LAP, _get_on_lap(frame, side))
	var level := 1.0 - smoothstep(0.25, 0.5, absf(hand.y - frame.local[SideRig.SH + side].y) / body.get_reach())
	out = lerpf(out, shoulder * _STRAIGHT, smoothstep(0.8, 0.95, reach) * level * (1.0 - met))
	var share := ahead
	if head.x > 0.0:
		var size := body.head_size
		var at_face := lerpf(lerpf(_ON_FACE, _CUPPED, maxf(head.y - 1.0, 0.0)), _MET, met)
		out = lerpf(out, lerpf(_BESIDE_HEAD, at_face, minf(head.y, 1.0)) * size, head.x)
		share = maxf(share, head.x)
		_aslant[side] = head.x * minf(head.y, 1.0) * size * (1.0 - met)
	if _waving[side] > 0.0:
		out = lerpf(out, maxf(_BESIDE_HEAD * body.head_size + _CLEAR_OF_HEAD, absf(body.wide[SideRig.HA + side])), _waving[side])
		share = maxf(share, _waving[side])
	_over_face[side] = head.x
	_share[side] = share
	_place[side] = out


# How far a hand is ahead of the trunk at its own height, 0..1.
static func _get_ahead(frame: SideFrame, side: int) -> float:
	const CLEAR := Vector2(-1.5, 4.0)
	const ON_BODY: float = 0.35
	const BENT := Vector2(0.6, 0.85)
	var hand := frame.local[SideRig.HA + side]
	var shape := AboveShape.get_shape(frame.body.head)
	var pelvis := frame.local[SideRig.PELVIS]
	var waist := frame.local[SideRig.WAIST]
	var neck := frame.local[SideRig.NECK]
	var middle: float
	var deep: float
	if hand.y > waist.y:
		var low := clampf((hand.y - waist.y) / maxf(pelvis.y - waist.y, 0.1), 0.0, 1.0)
		middle = lerpf(waist.x, pelvis.x, low)
		deep = shape.waist.y + shape.belly * 1.6
	else:
		var high := clampf((waist.y - hand.y) / maxf(waist.y - neck.y, 0.1), 0.0, 1.0)
		middle = lerpf(waist.x, neck.x, high)
		deep = lerpf(shape.waist.y + shape.belly * 1.6, shape.chest.y * 0.7 + shape.bust, high)
	# A bent arm holds its hand on the body, a hanging one passes beside it.
	var arm := hand - frame.local[SideRig.SH + side]
	deep *= lerpf(ON_BODY, 1.0, smoothstep(BENT.x, BENT.y, arm.length() / frame.body.get_reach()))
	return smoothstep(CLEAR.x, CLEAR.y, hand.x - middle - deep)


# How far a hand is down on the thighs, 0..1.
static func _get_on_lap(frame: SideFrame, side: int) -> float:
	var waist := frame.local[SideRig.WAIST].y
	return smoothstep(waist, lerpf(waist, frame.local[SideRig.PELVIS].y, 0.8), frame.local[SideRig.HA + side].y)


# Stretched up beside the head, 0..1.
static func _get_waving(frame: SideFrame, side: int) -> float:
	var arm := frame.local[SideRig.HA + side] - frame.local[SideRig.SH + side]
	var reach := frame.body.get_reach()
	return smoothstep(0.86, 0.93, arm.length() / reach) * smoothstep(0.35, 0.6, -arm.y / reach)


# x: how near the hand is to the head, 0..1; y: beside it (0), at the mouth
# (1) or cupped a little before it (2); z: as high as the brow, 0..1. A hand
# high over the head is not on it.
static func _get_on_head(frame: SideFrame, side: int) -> Vector3:
	const REACH := Vector2(12.5, 18.0)
	const OVER := Vector2(-22.0, -18.0)
	# Behind the lips: a hand at the ear, at the mouth and before it.
	const EAR: float = -12.0
	const MOUTH: float = -3.0
	const CUPPED: float = -0.5
	const ROUND: float = 1.5
	const BROW := Vector2(-10.5, -14.0)
	const MIDDLE := Vector2(2.0, -10.5)
	var size := frame.body.head_size
	var tilt := deg_to_rad(frame.trunk.head_lean)
	var on := (frame.local[SideRig.HA + side] - frame.local[SideRig.NECK]).rotated(-tilt) / size
	var near := 1.0 - smoothstep(REACH.x, REACH.y, on.distance_to(MIDDLE))
	near *= smoothstep(OVER.x, OVER.y, on.y)
	var from_lips := on.x - frame.body.lips.x / size
	var beside := clampf(inverse_lerp(MOUTH, EAR, from_lips), 0.0, 1.0)
	return Vector3(near, 1.0 - pow(beside, ROUND) + smoothstep(MOUTH, CUPPED, from_lips), smoothstep(-BROW.x, -BROW.y, -on.y))
