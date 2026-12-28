class_name AboveSolid
extends RefCounted
## A solved pose of a side-view figure standing in space, for the view from
## above: every joint where it truly is, arms and legs as far apart as they
## are seen from the front. All clips work here as they are.
## [codeblock]
## var solid := AboveSolid.new(motion.frame)
## var hand := solid.at[SideRig.HA]
## [/codeblock]

## Hands this near to the face or to each other lie before the middle.
const _TOUCHING: float = 15.0
const _TOGETHER: float = 8.0

## How far from the middle a rider's near leg goes round the horse.
const ASTRIDE: Dictionary[int, float] = {SideRig.HIP: 6.0, SideRig.KN: 15.5, SideRig.AN: 16.0, SideRig.TOE: 17.5, SideRig.SOLE: 16.0}

var frame: SideFrame
var at := PackedVector3Array()
## The way the body looks, up its back, and to its near side.
var ahead: Vector3
var up: Vector3
var side: Vector3
## The same for the head; they hold a point of it as SideHeadLines draws it.
var head := Transform3D()


func _init(of_frame: SideFrame) -> void:
	frame = of_frame
	at.resize(SideRig.JOINT_COUNT)
	for joint: int in SideRig.JOINT_COUNT:
		at[joint] = frame.stand(frame.local[joint], _get_true_aside(joint))
	if frame.pose.v[SidePose.HOLD] > 0.0:
		_place_shaft()
	side = Vector3(-frame.sine, 0.0, frame.cosine)
	up = (at[SideRig.NECK] - at[SideRig.PELVIS]).normalized()
	ahead = up.cross(side).normalized()
	_place_head()


## Where a point drawn beside the figure is, `aside` towards its near side.
func lift(seen: Vector2, aside: float) -> Vector3:
	return Vector3(seen.x - aside * frame.sine, -seen.y, aside * frame.cosine)


# Drawn from the side, arms and legs lie close together; the poses for the
# front know how far apart they are.
func _get_true_aside(joint: int) -> float:
	var v := frame.pose.v
	var body := frame.body
	var aside := frame.aside[joint]
	if joint == SideRig.TIP or joint == SideRig.MID:
		return aside + _get_true_aside(SideRig.HA) - frame.aside[SideRig.HA]
	if body.wide[joint] == SideBody.NONE or (v[SidePose.DUO] > 0.5 and SideFrame.CLASP.has(joint)):
		return aside
	aside += (body.wide[joint] - body.depth[joint]) * (1.0 - absf(frame.sine))
	if ASTRIDE.has(joint):
		aside = lerpf(aside, ASTRIDE[joint] / body.figure_scale, v[SidePose.ASTRIDE])
	if joint < SideRig.WR or joint > SideRig.FI_B:
		return aside
	var limb := (joint - SideRig.WR) % 2
	var way := 1.0 if limb == SideRig.NEAR else -1.0
	var hand := frame.local[SideRig.HA + limb]
	# A bent elbow brings the hand back before the body.
	var bent := clampf((v[SidePose.L + limb] - v[SidePose.U + limb] - 35.0) / 50.0, 0.0, 1.0)
	aside = lerpf(aside, way * absf(body.depth[SideRig.SH + limb]) * 0.75, bent * 0.8)
	var touching := maxf(
		clampf(1.6 - hand.distance_to(frame.local[SideRig.CHIN]) / _TOUCHING, 0.0, 1.0),
		clampf(2.0 - hand.distance_to(frame.local[SideRig.HA + 1 - limb]) / _TOGETHER, 0.0, 1.0) * bent)
	return lerpf(aside, way * 2.4, touching)


# It lies in the hands: in both when they hold it, else straight on.
func _place_shaft() -> void:
	const TWO_HANDS: float = 0.5
	var near := at[SideRig.HA]
	var lean := 0.0
	if frame.pose.v[SidePose.TWO] > TWO_HANDS:
		var far := at[SideRig.HA_B]
		var apart := Vector2(far.x - near.x, far.y - near.y).length()
		var toward := signf((frame.at[SideRig.TIP] - frame.at[SideRig.HA]).dot(frame.at[SideRig.HA_B] - frame.at[SideRig.HA]))
		near.z = lerpf(near.z, far.z, 0.3)
		lean = toward * clampf((far.z - near.z) / maxf(apart, 12.0), -0.35, 0.35)
	for joint: int in [SideRig.TIP, SideRig.BUTT, SideRig.MID]:
		var from := frame.at[joint] - frame.at[SideRig.HA]
		var along := from.length() * signf(from.dot(frame.at[SideRig.TIP] - frame.at[SideRig.BUTT]))
		at[joint] = Vector3(near.x + from.x, near.y - from.y, near.z + along * lean)


func _place_head() -> void:
	const LOOKS_ASIDE: float = 0.3
	var way := Vector2.from_angle(frame.head_turn)
	var fore := Vector3(way.x * frame.cosine, -way.y, way.x * frame.sine)
	var beside := side.rotated(fore.cross(side), deg_to_rad(frame.pose.v[SidePose.TILT]) * frame.sine) if frame.sine != 0.0 else side
	var crown := beside.cross(fore)
	var turned := -frame.pose.v[SidePose.GAZE] * LOOKS_ASIDE * absf(frame.sine)
	if turned != 0.0:
		fore = fore.rotated(crown, turned)
		beside = beside.rotated(crown, turned)
	var skull := SideSkull.get_skull(frame.body.head)
	var basis := Basis(fore, -crown, beside) * skull.size
	var neck := at[SideRig.NECK] + Vector3(skull.lead * frame.cosine, 0.0, skull.lead * frame.sine)
	head = Transform3D(basis, neck + basis * Vector3(skull.offset.x, skull.offset.y, 0.0))
