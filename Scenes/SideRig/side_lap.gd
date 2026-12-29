class_name SideLap
extends RefCounted
## Legs and the coat round them for whoever sits, kneels or cowers, seen from
## the front. The front view's own legs hang down from the hip; here thighs
## come towards us and shins may lie on the ground, so they are painted as
## solids, by the same code as for the view from above.
## [codeblock]
## var lap := SideLap.of(brush, subject)
## if lap != null: lap.paint(SideLap.Place.UNDER_SASH)
## [/codeblock]

## Bent far down, the trunk hides the lap; knees drawn up hide the sash.
enum Place { BEHIND, UNDER_SASH, OVER_SASH }


# Seen as SideFrame projects a front view: nothing is larger for being near.
class Eye:
	extends AboveView

	func _init() -> void:
		super(rad_to_deg(atan(SideFrame.GROUND_RISE)))

	func get_size(_point: Vector3) -> float:
		return 1.0

	func project(point: Vector3) -> Vector2:
		return Vector2(point.x, point.z * SideFrame.GROUND_RISE - point.y)

	func _down(way: Vector3) -> float:
		return way.z * SideFrame.GROUND_RISE - way.y


## Hip height, of a pose as clips count it, below which one is down.
const _LOW: float = 37.0

static var _eye := Eye.new()

var place: Place

var _brush: SideBrush
var _above: AboveSubject


## Null for all who stand, walk or leap, and for every other view.
static func of(brush: SideBrush, s: SideSubject) -> SideLap:
	if not s.is_full or not s.is_front or s.v[SidePose.HY] > _LOW or s.v[SidePose.ASTRIDE] > 0.0:
		return null
	return SideLap.new(brush, s)


func _init(brush: SideBrush, s: SideSubject) -> void:
	_brush = brush
	_above = _make_solid(brush, s)
	_keep_on_ground()
	place = _find_place(s.frame)


## The bench it sits on, under all of it; wide enough to be seen behind legs.
static func paint_bench(brush: SideBrush, s: SideSubject) -> void:
	if s.seat != null:
		return
	const HALF: float = 19.0
	const BESIDE: float = 9.0
	AboveGear.new(_make_solid(brush, s)).paint_bench(maxf(HALF, s.frame.body.wide[SideRig.EL] + BESIDE))


# With a subject of its own: AboveSubject moves the joints.
static func _make_solid(brush: SideBrush, s: SideSubject) -> AboveSubject:
	var own := SideSubject.new(s.frame, s.strands, s.look, s.face, s.look.palette, s.is_plain)
	own.colors = s.colors
	own.project = s.project
	own.is_above = true
	# Side by side both legs are in the same light.
	own.far = -1
	return AboveSubject.new(_eye, brush, own)


# Clips let a hidden knee sink into the ground; here both are seen.
func _keep_on_ground() -> void:
	var solid := _above.solid
	for side: int in 2:
		var knee := solid.at[SideRig.KN + side]
		solid.at[SideRig.KN + side].y = maxf(knee.y, _above.shape.leg.y)
		for joint: int in [SideRig.AN + side, SideRig.TOE + side, SideRig.SOLE + side]:
			solid.at[joint].y = maxf(solid.at[joint].y, 0.0)


static func _find_place(frame: SideFrame) -> Place:
	const OVER_KNEES: float = 4.0
	const UP: float = 3.0
	var knees := frame.local[SideRig.KN].max(frame.local[SideRig.KN_B])
	if frame.local[SideRig.NECK].x > knees.x + OVER_KNEES:
		return Place.BEHIND
	var highest := minf(frame.at[SideRig.KN].y, frame.at[SideRig.KN_B].y)
	return Place.OVER_SASH if highest < frame.at[SideRig.WAIST].y + UP else Place.UNDER_SASH


## Bent far down, the chest is before the sash as well. Between a chest and
## trousers of another colour it is missed sooner than on one long coat.
func hides_sash() -> bool:
	const ON_COAT: float = 10.0
	const ON_TROUSERS: float = 3.0
	var at := _above.s.frame.at
	return place == Place.BEHIND and at[SideRig.WAIST].y - at[SideRig.NECK].y < (ON_COAT if AboveDress.new(_above).is_skirted() else ON_TROUSERS)


## Paints it if this is its place in the order of the whole figure.
func paint(now: Place) -> void:
	if now != place:
		return
	if now == Place.UNDER_SASH:
		_brush.canvas.push_clip(_get_room())
	_paint_all()
	if now == Place.UNDER_SASH:
		_brush.canvas.pop_clip(1)


# From the middle of the sash down.
func _get_room() -> PackedVector2Array:
	const FAR_OFF: float = 90.0
	const SASH: float = 0.7
	var frame := _above.s.frame
	var at := frame.at[SideRig.WAIST].lerp(frame.at[SideRig.PELVIS], SASH)
	return PackedVector2Array([at + Vector2(-FAR_OFF, 0.0), at + Vector2(FAR_OFF, 0.0), at + Vector2(FAR_OFF, FAR_OFF), at + Vector2(-FAR_OFF, FAR_OFF)])


# On its sole, with the shin upright over it.
func _stands(side: int) -> bool:
	const UPRIGHT: float = 0.7
	var shin := _above.solid.at[SideRig.KN + side] - _above.solid.at[SideRig.AN + side]
	return shin.y > shin.length() * UPRIGHT


func _paint_all() -> void:
	var dress := AboveDress.new(_above)
	dress.has_coat_on_thighs = dress.is_skirted()
	var first := SideRig.NEAR if dress.get_legs_depth(SideRig.NEAR) < dress.get_legs_depth(SideRig.FAR) else SideRig.FAR
	var skirt := dress.get_skirt_depth()
	var is_skirt_painted := false
	for side: int in [first, 1 - first]:
		if not is_skirt_painted and not dress.is_skirted() and dress.get_legs_depth(side) > skirt:
			dress.paint_skirt()
			is_skirt_painted = true
		dress.paint_leg(side, _stands(side))
	if not is_skirt_painted:
		dress.paint_skirt()
