class_name SideStrands
extends RefCounted
## Everything soft on a side-view figure: hair, side lock, ribbons, the
## two coat tails, the corners of wide sleeves (SideCuff) and a long beard.
## Each strand is a chain of angles on springs, stiff at the
## root and loose at the tip, so it follows late, never whips and never
## enters the back or the legs. SideScabbard is the scabbard's swing.
## [codeblock]
## strands.step(frame, travel, SideMotion.STEP_SEC)
## var tip := strands.points[SideStrands.HAIR][-1]
## [/codeblock]

enum { HAIR, LOCK, RIBBON_A, RIBBON_B, TAIL_F, TAIL_B, CUFF_F, CUFF_B, BEARD, CAPE, STRAND_COUNT }

## Hair: how much wind it takes, the breeze's lift and sway, spring and
## damping at root and tip, the widest angle and the bend between links.
const HAIR_TUNING: Array[Dictionary] = [
	{"air": 0.0052, "lift": 0.1, "sway": 0.17, "spring": Vector2(95, 38), "damp": Vector2(17, 9.5), "reach": 1.45, "bend": 0.2},
	{"air": 0.0026, "lift": 0.04, "sway": 0.09, "spring": Vector2(150, 90), "damp": Vector2(20, 14), "reach": 0.75, "bend": 0.22},
	{"air": 0.0068, "lift": 0.3, "sway": 0.26, "spring": Vector2(110, 52), "damp": Vector2(17, 10), "reach": 1.6, "bend": 0.26},
	{"air": 0.0058, "lift": 0.16, "sway": 0.22, "spring": Vector2(100, 48), "damp": Vector2(16, 10), "reach": 1.5, "bend": 0.26},
]
## A cloak: heavier, and close to the back.
const CAPE_TUNING: Dictionary = {"air": 0.0036, "lift": 0.05, "sway": 0.06, "spring": Vector2(120, 60), "damp": Vector2(20, 13), "reach": 1.1, "bend": 0.16}
## Coat tails, then a gown's: how much the wind of the way pulls, seconds the
## cloth is late (at the sash, and more towards the hem) and spring and
## damping when the leg draws back and when it pushes, the bend between
## links, where it lies on thigh and shin, the shin's least angle ahead and
## behind, and how far the hem leans with a step seen from the front.
const TAIL_TUNING: Array[Dictionary] = [
	{"pull": 0.0042, "late": Vector2(0.04, 0.1), "pushed": Vector2(0.04, 0.1), "spring": Vector2(420, 420), "damp": Vector2(26, 26), "bend": Vector2(0.42, 0.3), "lie": Vector4(3, 11, 15, 27), "shin": Vector2(-0.35, -0.35), "off": 0.06, "lean": 0.011},
	{"pull": 0.0018, "late": Vector2(0.06, 0.12), "pushed": Vector2(0.012, 0.02), "spring": Vector2(420, 1100), "damp": Vector2(26, 52), "bend": Vector2(0.6, 0.42), "lie": Vector4(4, 15, 18, 34), "shin": Vector2(-0.08, -0.12), "off": 0.03, "lean": 0.006},
]
## Rate of the breeze, radians a second.
const BREEZE: float = 2.6
const FLUTTER: float = 9.4248
## Where the cloth bends over the knee was drawn for a thigh this long.
const THIGH: float = 23.0


## One strand's state between steps.
class Strand:
	extends RefCounted
	var kind: int
	var cord: SideCords.Cord
	var angles := PackedFloat32Array()
	var speeds := PackedFloat32Array()
	## Coat tails: the leg angle as the cloth has noticed it so far, and
	## the sideways lean seen from the front.
	var legs := PackedFloat32Array()
	var sideways := PackedFloat32Array()
	var root := Vector2.ZERO
	var velocity := Vector2.ZERO
	var side_x: float = 0.0
	var side_speed: float = 0.0
	var is_new: bool = true
	## Sleeves: the corner and its wrist in space.
	var corner := Vector3.ZERO
	var corner_speed := Vector3.ZERO
	var wrist := Vector3.ZERO

	func _init(strand_kind: int, of_cord: SideCords.Cord) -> void:
		kind = strand_kind
		cord = of_cord
		var links := cord.count - 1
		angles.resize(links)
		angles.fill(0.1 if kind < TAIL_F else 0.15)
		speeds.resize(links)
		sideways.resize(links)

	func copy() -> Strand:
		var other := Strand.new(kind, cord)
		other.angles = angles.duplicate()
		other.speeds = speeds.duplicate()
		other.legs = legs.duplicate()
		other.sideways = sideways.duplicate()
		other.root = root
		other.velocity = velocity
		other.side_x = side_x
		other.side_speed = side_speed
		other.is_new = is_new
		other.corner = corner
		other.corner_speed = corner_speed
		other.wrist = wrist
		return other

	## Follows its anchor; returns after easing the anchor's velocity.
	func follow(anchor: Vector2, delta: float, ease_share: float) -> void:
		if is_new:
			root = anchor
		velocity += ((anchor - root) / delta - velocity) * ease_share
		root = anchor


var points: Array[PackedVector2Array] = []
## Seconds, drives the breeze.
var clock: float = 0.0

var _strands: Array[Strand] = []


func _init(cords: Dictionary[int, SideCords.Cord] = {}) -> void:
	for kind: int in STRAND_COUNT:
		var chain := PackedVector2Array()
		if cords.has(kind):
			_strands.append(Strand.new(kind, cords[kind]))
			chain.resize(cords[kind].count)
		points.append(chain)


func copy() -> SideStrands:
	var other := SideStrands.new()
	other.clock = clock
	other.points = points.duplicate(true)
	for strand: Strand in _strands:
		other._strands.append(strand.copy())
	return other


## The figure was put somewhere else or turned round: no wind from that.
func forget_travel() -> void:
	for strand: Strand in _strands:
		strand.is_new = true


## `travel`: how far the figure has gone ahead on its own, in rig units,
## besides the pose's x.
func step(frame: SideFrame, travel: float, delta: float) -> void:
	clock += delta
	for strand: Strand in _strands:
		if strand.kind == CUFF_F or strand.kind == CUFF_B:
			points[strand.kind] = SideCuff.step(strand, frame, strand.kind - CUFF_F, travel, delta)
			strand.is_new = false
			continue
		var joint := strand.cord.anchor
		var anchor := frame.at[joint]
		if frame.is_flat:
			anchor.x = frame.pose.v[SidePose.X] + frame.local[joint].x
		anchor.x += travel
		if strand.kind < TAIL_F or strand.kind == CAPE:
			strand.follow(anchor, delta, 1.0 - pow(1.0 - 0.035, delta * 240.0))
			_step_hair(strand, frame, delta)
		elif strand.kind == BEARD:
			strand.follow(anchor, delta, 1.0 - pow(1.0 - 0.05, delta * 240.0))
			_step_beard(strand, frame, delta)
		else:
			strand.follow(anchor, delta, 1.0 - pow(1.0 - 0.1, delta * 240.0))
			_step_tail(strand, frame, delta)
		strand.is_new = false


# Hair angles run from straight down towards the back, in the body's frame.
func _step_hair(strand: Strand, frame: SideFrame, delta: float) -> void:
	var tuning := CAPE_TUNING if strand.kind == CAPE else HAIR_TUNING[strand.kind]
	var links := strand.angles.size()
	var length := strand.cord.segment
	var heading := 1.0 if frame.is_flat else frame.face
	var blow := atan2(clampf(strand.velocity.x * heading, -80.0, 330.0) * float(tuning["air"]), 1.0 - clampf(strand.velocity.y, -200.0, 200.0) * 0.0018)
	var spine := frame.local[SideRig.NECK] - frame.local[SideRig.PELVIS]
	var low := frame.head_turn - frame.rotation if strand.kind == LOCK else atan2(spine.x, -spine.y) - 0.02
	var wind := angle_difference(0.0, blow - frame.rotation)
	var spring: Vector2 = tuning["spring"]
	var damp: Vector2 = tuning["damp"]
	var bend: float = tuning["bend"]
	var chain := points[strand.kind]
	var at := frame.at[strand.cord.anchor]
	_follow_sideways(strand, frame, at.x, delta)
	chain[0] = at
	for i: int in links:
		var t := float(i) / (links - 1)
		var beat := clock * BREEZE - t * 2.4 + strand.cord.count
		var wave := float(tuning["lift"]) * (0.4 + 0.6 * t) + float(tuning["sway"]) * (0.25 + 0.75 * t) * sin(beat)
		var want := clampf(wind * (0.75 + 0.25 * t) + wave, low, low + float(tuning["reach"]))
		if i > 0:
			want = clampf(want, strand.angles[i - 1] - bend, strand.angles[i - 1] + bend)
		strand.speeds[i] += ((want - strand.angles[i]) * lerpf(spring.x, spring.y, t) - strand.speeds[i] * lerpf(damp.x, damp.y, t)) * delta
		strand.angles[i] += strand.speeds[i] * delta
		if strand.angles[i] < low - 0.04:
			strand.angles[i] = low - 0.04
			strand.speeds[i] = maxf(0.0, strand.speeds[i])
		var turned := strand.angles[i] + frame.rotation
		at.x -= sin(turned) * length * frame.cosine
		if frame.is_flat:
			at.x += length * absf(frame.sine) * (0.3 + t) * (sin(beat + t * 0.2) * 0.12 - clampf(strand.side_speed * 0.012, -0.4, 0.4))
		at.y = minf(-1.2, at.y + cos(turned) * length)
		chain[i + 1] = at
	points[strand.kind] = chain


# A beard hangs straight down from the chin and never enters the chest.
func _step_beard(strand: Strand, frame: SideFrame, delta: float) -> void:
	var links := strand.angles.size()
	var length := strand.cord.segment
	var heading := 1.0 if frame.is_flat else frame.face
	var chest := frame.local[SideRig.WAIST] - frame.trunk.nape
	var low := atan2(chest.x, chest.y) + 0.12
	var pull := -clampf(strand.velocity.x * heading, -160.0, 160.0) * 0.0035
	var chain := points[strand.kind]
	var at := frame.at[strand.cord.anchor]
	chain[0] = at
	for i: int in links:
		var t := float(i) / (links - 1)
		var wave := sin(clock * BREEZE - t * 2.0)
		var want := maxf(low, 0.22 * (1.0 - t) + pull * (0.4 + 0.6 * t) + wave * 0.05 * (0.3 + t))
		strand.speeds[i] += ((want - strand.angles[i]) * (130.0 - 60.0 * t) - strand.speeds[i] * (17.0 - 6.0 * t)) * delta
		strand.angles[i] += strand.speeds[i] * delta
		var turned := strand.angles[i] - frame.rotation
		at.x += sin(turned) * length * frame.cosine + absf(frame.sine) * wave * 0.1 * t
		at.y = minf(-1.0, at.y + cos(turned) * length)
		chain[i + 1] = at
	points[strand.kind] = chain


# Seen from the front the hair trails the sway of the hips.
func _follow_sideways(strand: Strand, frame: SideFrame, x: float, delta: float) -> void:
	if not frame.is_flat:
		strand.side_speed = 0.0
	elif strand.is_new:
		strand.side_speed = 0.0
	else:
		strand.side_speed += ((x - strand.side_x) / delta - strand.side_speed) * (1.0 - pow(1.0 - 0.03, delta * 240.0))
	strand.side_x = x


# Coat tails hang along the body out of the sash, lie over the thigh that
# reaches farthest on their side, then drop along the shin.
func _step_tail(strand: Strand, frame: SideFrame, delta: float) -> void:
	var side := 1.0 if strand.kind == TAIL_F else -1.0
	var links := strand.angles.size()
	var tuning := TAIL_TUNING[int(strand.cord.is_gown)]
	var rest := _rest_angles(frame, side, links, strand.cord.segment, tuning)
	var late: Vector2
	var bend: Vector2 = tuning["bend"]
	if strand.legs.is_empty():
		strand.legs = rest.duplicate()
	var heading := 1.0 if frame.is_flat else frame.face
	var pull := side * angle_difference(0.0, atan2(-clampf(strand.velocity.x, -420.0, 420.0) * heading * float(tuning["pull"]), 1.0 - clampf(strand.velocity.y, -260.0, 260.0) * 0.0022) + frame.rotation)
	var gust := clampf(strand.velocity.length() / 200.0, 0.0, 1.0)
	for i: int in links:
		var t := float(i) / (links - 1)
		var wave := sin(clock * BREEZE - t * 4.2) * 0.05 * (0.3 + t) + sin(clock * FLUTTER - t * 5.4 + side) * 0.3 * gust * t
		# The cloth notices the leg late, later towards the hem.
		var pushed := int(rest[i] > strand.legs[i])
		late = tuning["pushed" if pushed else "late"]
		strand.legs[i] += (rest[i] - strand.legs[i]) * minf(1.0, delta / (late.x + late.y * t))
		var low := strand.legs[i]
		var want := clampf(pull * (0.5 + 0.5 * t), low, low + 1.25 * smoothstep(-0.1, 0.45, t)) + wave
		if i > 0:
			want = clampf(want, strand.angles[i - 1] - bend.x, strand.angles[i - 1] + bend.y)
		strand.speeds[i] += ((want - strand.angles[i]) * (float(tuning["spring"][pushed]) - 290.0 * t) - strand.speeds[i] * (float(tuning["damp"][pushed]) - 12.0 * t)) * delta
		strand.angles[i] += strand.speeds[i] * delta
	_lay_tail(strand, frame, side, delta)


func _rest_angles(frame: SideFrame, side: float, links: int, length: float, tuning: Dictionary) -> PackedFloat32Array:
	var lie: Vector4 = tuning["lie"]
	var local := frame.local
	var near := SideRig.NEAR
	if _bone_angle(local, SideRig.HIP + near, SideRig.KN + near, side) <= _bone_angle(local, SideRig.HIP_B, SideRig.KN_B, side):
		near = SideRig.FAR
	var thigh := _bone_angle(local, SideRig.HIP + near, SideRig.KN + near, side)
	var shin := maxf(_bone_angle(local, SideRig.KN + near, SideRig.AN + near, side), float(tuning["shin"][0 if side > 0.0 else 1])) - float(tuning["off"])
	var spine := local[SideRig.WAIST] - local[SideRig.PELVIS]
	# On a seat the cloth lies on the thigh from the sash on.
	var sitting := clampf((thigh - 0.7) / 0.5, 0.0, 1.0) * minf(1.0, frame.pose.v[SidePose.SET])
	var top := minf(-side * atan2(spine.x, -spine.y) + 0.12 + sitting * 1.2, thigh)
	# Short legs bend the cloth sooner.
	var short := 1.0 / minf(frame.body.leg_scale, 1.0)
	var out := PackedFloat32Array()
	out.resize(links)
	for i: int in links:
		var down := (i + 0.5) * length * short
		var angle := lerpf(top, thigh - 0.1 + sitting * 0.16, smoothstep(lie.x * (1.0 - sitting), lie.y - sitting * 6.0, down))
		out[i] = lerpf(angle, shin, smoothstep(lie.z + sitting * 4.0, lie.w, down))
	return out


func _lay_tail(strand: Strand, frame: SideFrame, side: float, delta: float) -> void:
	var length := strand.cord.segment
	var links := strand.angles.size()
	var lean_share: float = TAIL_TUNING[int(strand.cord.is_gown)]["lean"]
	var stride := (frame.local[SideRig.KN].x - frame.local[SideRig.KN_B].x) * side
	var chain := points[strand.kind]
	var at := frame.at[strand.cord.anchor]
	chain[0] = at
	for i: int in links:
		if frame.is_flat:
			# From the front, forward and back only shorten the cloth; its
			# hem leans with the leg that steps and the hips.
			var t := float(i) / (links - 1)
			var angle := strand.angles[i] * side
			var lean := -frame.sine * stride * lean_share * smoothstep(0.0, 0.8, t) + sin(clock * BREEZE - t * 2.6 + side) * 0.05 * t
			strand.sideways[i] += (lean - strand.sideways[i]) * minf(1.0, delta / (0.05 + 0.09 * t))
			at.x += (sin(angle) * frame.cosine + strand.sideways[i] * absf(frame.sine)) * length
			at.y = minf(-1.0, at.y + (cos(angle) * cos(strand.sideways[i]) + sin(angle) * frame.sine * 0.2) * length)
		else:
			var angle := strand.angles[i] * side - frame.rotation
			at.x += sin(angle) * length * frame.face
			at.y = minf(-1.0, at.y + cos(angle) * length)
		chain[i + 1] = at
	points[strand.kind] = chain


static func _bone_angle(local: PackedVector2Array, from: int, to: int, side: float) -> float:
	var step := local[to] - local[from]
	return atan2(step.x, step.y) * side
