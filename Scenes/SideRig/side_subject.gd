class_name SideSubject
extends RefCounted
## One figure at one moment, as the painters of its parts need it.

var frame: SideFrame
## Shown pose fields, joints as seen and their depth, straight from `frame`.
var v: PackedFloat32Array
var at: PackedVector2Array
var depth: PackedFloat32Array
var strands: Array[PackedVector2Array]
var look: SideLook
var face: SideFace
var colors: PackedColorArray
var is_plain: bool
var is_modern: bool
## No sash, no bracers, no boots: parts that a costume may do without.
var has_sash: bool
var has_plain_sleeves: bool
var has_shoes: bool
## Skin in place of a coat, or of trousers.
var has_bare_chest: bool
var has_bare_legs: bool
var is_short_haired: bool
var is_hair_up: bool
## A woman's long hair, tied, comes out below an iron helmet.
var is_sturdy: bool = false ## A leading man: stronger legs, bigger feet.
var is_lead: bool = false ## A leading part: cut finer than the rest.
var has_low_tail: bool
## No sword on it.
var is_bare: bool
var has_scabbard: bool
## A spear in its hands; not while it flies, nor one that goes with a shield
## (SideShieldPainter).
var has_spear: bool
## A torch, a wand or a staff.
var has_light: bool
## Holds a staff before the body, seen from the front: shaft and fists
## lie over everything (SideDress paints them last).
var is_clasping: bool
var has_shield: bool
## Seen from front or back; `is_side` is neither.
var is_full: bool
var is_front: bool
var is_back: bool
var is_side: bool
## Half turned towards us, whichever of them it counts as.
var is_quarter: bool
## The limb nearer to us, and the other.
var near: int
var far: int
## 1 for a full arm, less for the slender one.
var arm_width: float
## Its coat goes on below the sash.
var has_skirt: bool
## A prop of the store it carries, or null.
var carried: SideCarried
## A seat of the scene it takes in place of its own, or null.
var seat: SidePlace
## Where a point of the figure's flat space is seen: func(point: Vector2,
## z: float) -> Vector2. The view from above has its own.
var project: Callable
## Towards the eye in that same space, but with y up.
var eye: Vector3
## Painted by AbovePainter.
var is_above: bool = false
## func() -> void, called once all but the near arm is painted from the side.
var before_arm: Callable

var _shield: SideShieldShape


func _init(shown: SideFrame, strand_points: Array[PackedVector2Array], worn: SideLook, shown_face: SideFace, palette: SidePalette, plain: bool) -> void:
	frame = shown
	project = shown.project
	eye = Vector3(shown.sine, 0.0, shown.cosine)
	v = shown.pose.v
	at = shown.at
	depth = shown.depth
	strands = strand_points
	look = worn
	face = shown_face
	colors = palette.colors
	is_plain = plain
	is_modern = worn.is_modern()
	var costume := worn.costume
	has_sash = not is_modern if costume == null else costume.has_sash and not is_modern
	has_plain_sleeves = is_modern if costume == null else not (costume.has_bracers or costume.has_short_sleeves)
	has_shoes = is_modern if costume == null else not costume.has_boots
	has_bare_chest = costume != null and costume.has_bare_chest
	has_bare_legs = costume != null and costume.has_bare_legs
	is_short_haired = worn.hair == SideLook.Hair.SHORT or worn.hair == SideLook.Hair.CROPPED
	is_hair_up = worn.hair in [SideLook.Hair.BUN, SideLook.Hair.TOPKNOT, SideLook.Hair.SHAVED, SideLook.Hair.BUNS, SideLook.Hair.TUFT] or SideHat.hides_hair(worn.hat)
	is_lead = shown.body.build != Vector3.ONE
	is_sturdy = shown.body.build.x > 1.0
	has_low_tail = worn.hat == SideLook.Hat.IRON and worn.hair == SideLook.Hair.LONG and shown.body.head == SideBody.Head.WOMAN
	is_bare = v[SidePose.BARE] > 0.0
	has_light = SideShaft.has_light(v)
	has_shield = v[SidePose.SHIELD] > 0.0
	has_scabbard = not is_bare and not has_shield
	has_spear = v[SidePose.HOLD] > 0.0 and not has_shield
	is_full = shown.is_full
	is_front = shown.view == SideFrame.View.FRONT
	is_back = shown.view == SideFrame.View.BACK
	is_clasping = is_full and is_front and int(v[SidePose.HOLD]) == SideShaft.STAFF and v[SidePose.LOOSE] <= 0.0
	is_side = shown.view == SideFrame.View.SIDE
	is_quarter = shown.is_quarter
	near = SideRig.FAR if shown.is_flat and shown.cosine < 0.0 else SideRig.NEAR
	far = SideRig.FAR - near
	has_skirt = not is_modern
	# `slim` of the reference: how much of a full arm's flesh is gone.
	arm_width = maxf(0.88, clampf((absf(shown.sine) - 0.6) / 0.25, 0.0, 1.0)) if shown.is_flat else 0.88


## Where its shield is, worked out once for all passes.
func get_shield() -> SideShieldShape:
	if _shield == null:
		_shield = SideShieldShape.new(frame, project)
	return _shield


## Runs `paint`, which draws the far arm: with the joints of a full arm, made
## smaller as a whole (SideFrame.far_arm), so its sleeve and hand shrink too.
func paint_far_arm(brush: SideBrush, paint: Callable) -> void:
	var smaller := frame.far_arm
	if smaller == Transform2D.IDENTITY:
		paint.call()
		return
	var full := smaller.affine_inverse()
	var before := {"at": at, "strands": strands, "place": brush.place}
	at = at.duplicate()
	for index: int in SideFrame.FAR_ARM:
		at[index] = full * at[index]
	strands = strands.duplicate()
	strands[SideStrands.CUFF_B] = full * strands[SideStrands.CUFF_B]
	brush.place *= smaller
	brush.canvas.transform = brush.place
	paint.call()
	at = before.at
	strands = before.strands
	brush.place = before.place
	brush.canvas.transform = brush.place


## Seen from the front with that hand at the face: it lies over the head.
func is_before_face(side: int) -> bool:
	return is_front and frame.front != null and frame.front.get_over_face(side) > 0.3


func joint(first: int, side: int) -> Vector2:
	return at[first + side]


## How far the limb's end reaches towards us from its start. A forearm that
## goes up to the face always comes before the body.
func get_lead(from: int, to: int, side: int) -> float:
	const TO_FACE: float = 12.0
	var lead := depth[to + side] - depth[from + side]
	return maxf(lead, TO_FACE) if (to == SideRig.HA or to == SideRig.WR) and is_before_face(side) else lead


## A bone leaning away from us faces the ground and is darker, 0..1.
func get_slope(from: int, to: int, side: int, length: float) -> float:
	return clampf(-get_lead(from, to, side) / length, 0.0, 1.0)


## The slope from the collar to the round of the shoulder, seen from front or
## back, in one line. `radius`: of the sleeve there.
func get_shoulder_slope(side: int, radius: float) -> PackedVector2Array:
	const COLLAR := Vector2(3.0, -0.7)
	const WITHIN := Vector2(1.5, 5.0)
	var neck := at[SideRig.NECK]
	var shoulder := joint(SideRig.SH, side)
	var way := 1.0 if shoulder.x >= neck.x else -1.0
	var hull := SideBrush.dot(shoulder, radius)
	hull.append_array([neck + COLLAR * Vector2(way, 1.0), neck + WITHIN * Vector2(way, 1.0)])
	return Geometry2D.convex_hull(hull).slice(1)


## The dark side of a bone seen from front or back: the light stands above
## on the right, and the dark ends before the joint, so knees, elbows and
## ankles stay apart. `from`: it begins only there, growing out of the edge.
static func form(a: Vector2, b: Vector2, start: float, end: float, from: float = 0.0) -> PackedVector2Array:
	var side := (b - a).normalized().orthogonal() * -1.0
	var light := side.x * 0.8 - side.y * 0.6
	var dark := side * (-1.0 if light > 0.0 else 1.0)
	var depth_share := 0.72 - 0.3 * absf(light)
	var middle := (start + end) / 2.0
	var steps: Array[Vector2] = [
		Vector2(-0.25, start * 1.6), Vector2(-0.25, start * depth_share), Vector2(0.25, start * depth_share),
		Vector2(0.6, middle * (depth_share + 0.16)), Vector2(0.86, end * 1.12), Vector2(0.86, end * 1.6),
	]
	if from > 0.0:
		steps = [
			Vector2(from, start * 1.7), Vector2(from, start * 1.1), Vector2((from + 0.7) / 2.0, middle * (depth_share + 0.12)),
			Vector2(0.72, middle * (depth_share + 0.16)), Vector2(0.9, end * 1.12), Vector2(0.9, end * 1.6),
		]
	var points := PackedVector2Array()
	for step: Vector2 in steps:
		points.append(a.lerp(b, step.x) + dark * step.y)
	return ShapeCanvas.smooth(points, 8)
