class_name BeastLegShape
extends RefCounted
## The outlines of one leg on one frame: the leg itself, the ham round the
## seat bone of a hind leg, and hoof or paw.

const _CORONET: PackedVector2Array = [Vector2(-3.4, -5.4), Vector2(2.4, -6.0)]
const _SOLE: PackedVector2Array = [Vector2(5.6, -0.2), Vector2(-4.4, -0.2)]
const _PAW: PackedVector2Array = [
	Vector2(-5.2, -5.4), Vector2(-6.0, -2.0), Vector2(-4.6, 0.0), Vector2(4.0, 0.1), Vector2(6.6, -0.6), Vector2(7.0, -3.0), Vector2(4.6, -5.4), Vector2(0.0, -7.2),
]
const _CLAWS: PackedVector2Array = [Vector2(7.2, -0.8), Vector2(5.0, -0.2), Vector2(2.6, 0.0)]

var leg: BeastLeg
var tube: BeastTube
## Hind legs only.
var ham: BeastTube
## Round shapes that belong to the leg: the seat, or a sharply bent knee.
var rounds: Array[PackedVector2Array] = []
## Hoof or paw.
var foot: PackedVector2Array
## From the ankle down to the hoof.
var pastern := PackedVector2Array()
## Where hoof and pastern meet, and the cleft of cloven ones.
var rim := PackedVector2Array()
var cleft := PackedVector2Array()
var toes: Array[PackedVector2Array] = []
var claws: Array[PackedVector2Array] = []
## A folded hind leg: thigh and shin lie on each other.
var is_tight: bool = false

var _foot_place: Transform2D


func _init(solved: BeastLeg, kind: BeastKind, pose: BeastPose) -> void:
	leg = solved
	var limb := leg.get_limb()
	var radii := limb.radii
	var muscle := leg.upper.lerp(leg.lower, 0.45)
	if leg.is_hind:
		muscle += (leg.lower - leg.upper).orthogonal() * -0.06
	tube = BeastTube.new([leg.root, leg.upper, muscle, leg.lower, leg.lower.lerp(leg.ankle, 0.55), leg.ankle], radii, 6)
	if _is_bent():
		tube.round_off()
	var folded := limb.bones[0] + limb.bones[1]
	if leg.is_hind:
		_build_ham(radii, leg.root.distance_to(leg.lower) / folded)
		is_tight = (kind.is_hoofed or pose.v[BeastPose.FOLD_HIND] > 0.05) and leg.root.distance_to(leg.lower) < 0.58 * folded
	elif leg.upper.distance_to(leg.ankle) < 0.45 * folded:
		rounds.append(BeastPen.oval(leg.lower, Vector2.ONE * radii[3] * 1.15))
	_foot_place = Transform2D(leg.turn, Vector2.ONE * limb.paw, 0.0, leg.toe)
	if kind.is_hoofed:
		_build_hoof(radii[5], kind.is_cloven)
	else:
		_build_paw()


## All of the leg but the foot.
func get_areas() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = [tube.outline]
	if ham != null:
		out.append(ham.outline)
	return out


# Bent so far that the outline crosses itself in the crook.
func _is_bent() -> bool:
	const SHARP: float = 1.1
	var bone := leg.lower - leg.upper
	return absf((leg.upper - leg.root).angle_to(bone)) > SHARP or absf(bone.angle_to(leg.ankle - leg.lower)) > SHARP


# The back of the thigh curves in down to the level of the stifle.
func _build_ham(radii: PackedFloat32Array, opened: float) -> void:
	var end := leg.upper.lerp(leg.lower, 0.8)
	var middle := leg.seat.lerp(end, 0.56).lerp(leg.upper, 0.12 * smoothstep(0.0, 1.0, (opened - 0.6) / 0.22))
	ham = BeastTube.new([leg.seat, middle, end], [radii[0] * 0.64, radii[1] * 0.62, radii[3] * 0.95], 5)
	rounds.append(BeastPen.oval(leg.seat, Vector2.ONE * radii[0] * 0.64))


func _build_hoof(radius: float, is_cloven: bool) -> void:
	var top := _foot_place * _CORONET
	foot = top + _foot_place * _SOLE
	var along := (leg.ankle - top[0].lerp(top[1], 0.5)).normalized()
	var across := Vector2(-along.y, along.x) * radius
	if (top[1] - top[0]).dot(across) < 0.0:
		across = -across
	pastern = [top[0], top[1], leg.ankle + across, leg.ankle - across]
	rim = _foot_place * PackedVector2Array([Vector2(-3.9, -4.0), Vector2(3.2, -4.4)])
	if is_cloven:
		cleft = _foot_place * PackedVector2Array([Vector2(1.6, -5.0), Vector2(3.0, -0.4)])


func _build_paw() -> void:
	foot = _foot_place * BeastCurve.loop(_PAW)
	toes = [_foot_place * PackedVector2Array([Vector2(4.9, -0.8), Vector2(4.5, -2.9)]), _foot_place * PackedVector2Array([Vector2(2.2, -0.6), Vector2(1.9, -2.6)])]
	for at: Vector2 in _CLAWS:
		claws.append(_foot_place * PackedVector2Array([at, at + Vector2(3.8, 1.8), at + Vector2(-1.4, -1.4)]))
