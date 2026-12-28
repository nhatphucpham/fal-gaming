class_name BeastRider
extends RefCounted
## A side-rig figure on a horse: it keeps its own clips, weapon and clothes
## while SideSeat holds it in the saddle, and it is painted in the horse's
## own canvas, under the near legs.
## [codeblock]
## var figure := CreatureFigure.new(CreatureRig.make(&"horse"))
## figure.rider = BeastRider.new(look)
## figure.rider.follow(figure.motion)
## figure.rider.motion.step(delta)
## [/codeblock]

const _REST: StringName = &"clip.stand"
## Weapons that leave the near hand free while nobody fights.
const _FREE_HANDED: Array[SideLook.Weapon] = [SideLook.Weapon.NONE, SideLook.Weapon.SWORD]

var motion: SideMotion
var look: SideLook
var face := SideFace.new()

var _painter := SidePainter.new()
var _above: AbovePainter
## Of the figure beside the horse: children are small.
var _size: float


func _init(worn: SideLook) -> void:
	look = worn
	motion = SideMotion.new(worn)
	motion.seat = SideSeat.new()
	_size = motion.body.figure_scale


## Takes the saddle's present place; call it before the motion steps.
func follow(horse: CreatureMotion) -> void:
	const SEAT := Vector2(-1.0, -5.6)
	const REFERENCE_LEG: float = 45.5
	horse.solve()
	var frame := (horse.rig as BeastRig).frame
	var saddle := BeastTack.get_seat(frame)
	var turn := saddle.get_rotation()
	var wind: float = frame.pose.v[BeastPose.WIND]
	var up := rad_to_deg(frame.pose.v[BeastPose.PITCH])
	var leg := (motion.body.thigh + motion.body.shin) / REFERENCE_LEG
	var hips := saddle.origin + (SEAT - Vector2(0.0, 3.0 * wind)).rotated(turn)
	var seat := motion.seat
	seat.hips = hips / _size
	seat.ankle = hips / _size + (Vector2(9.0 - 5.0 * wind, 36.5) * leg).rotated(turn * 0.8)
	seat.foot_deg = -8.0 + up * 0.5
	seat.lean = Vector3(3.0 + 19.0 * wind - 0.12 * up, 2.0 + 5.0 * wind, -5.0 - 12.0 * wind)
	seat.hands = hips / _size + Vector2(17.0 + 5.0 * wind, -10.0 - wind).rotated(turn * 0.25)
	var is_resting := motion.clip_id == _REST
	seat.holds_reins = [is_resting and _FREE_HANDED.has(look.weapon), is_resting]
	motion.travel = horse.travel / _size


func step(delta: float) -> void:
	motion.step(delta)
	if motion.has_ended():
		rest()


func play(clip_id: StringName) -> void:
	motion.play(clip_id)


## Hands back on the reins.
func rest() -> void:
	if motion.clip_id != _REST:
		motion.play(_REST)


## Hurt, it lies forward on the horse's neck.
func set_slumped(is_slumped: bool) -> void:
	motion.seat.slump = 1.0 if is_slumped else 0.0


func get_head_y() -> float:
	return motion.frame.at[SideRig.NECK].y * _size


## The top of the head, in the horse's units.
func get_crown() -> Vector2:
	return motion.frame.at[SideRig.CROWN] * _size


## Between its eyes, in the horse's units.
func get_eyes() -> Vector2:
	const EYES_UP: float = 0.96
	const EYES_AHEAD: float = 4.4
	return (motion.frame.at[SideRig.NECK].lerp(motion.frame.at[SideRig.CROWN], EYES_UP) + Vector2(EYES_AHEAD, 0.0)) * _size


## Where its arrow or light leaves.
func get_launch() -> Vector2:
	var fields := motion.frame.pose.v
	return motion.frame.at[SideShaft.get_head(fields) if SideShaft.has_light(fields) else SideRig.HA_B] * _size


func get_palm() -> Vector2:
	return motion.frame.at[SideRig.HA_B] * _size


func get_swing(place: Transform2D) -> BladeSwing:
	return BladeSwing.of(motion, place * Transform2D(0.0, Vector2(_size, _size), 0.0, Vector2.ZERO))


func forget_travel(travel: float) -> void:
	motion.forget_travel(travel / _size)
	motion.seat.forget()


func paint(pen: BeastPen, horse: CreatureMotion) -> void:
	var frame := (horse.rig as BeastRig).frame
	BeastTack.paint_saddle(pen, frame)
	var hand := motion.frame.at[SideRig.HA_B] * _size
	BeastTack.paint_bridle(pen, frame, BeastTack.get_pommel(frame).lerp(hand, motion.seat.get_reins(SideRig.FAR)))
	_painter.canvas = pen.canvas
	_painter.base = Transform2D(0.0, Vector2(_size, _size), 0.0, Vector2.ZERO)
	_painter.paint(motion.frame, motion.strands.points, look, face)
	pen.leave()
	BeastTack.paint_stirrup(pen, motion.frame.at[SideRig.AN] * _size)


## The same as it is seen from above, saddle and reins apart.
func paint_above(pen: BeastPen, view: AboveView) -> void:
	if _above == null:
		_above = AbovePainter.new(_painter.brush)
	_painter.canvas = pen.canvas
	_above.base = Transform2D(0.0, Vector2(_size, _size), 0.0, Vector2.ZERO)
	_above.paint(motion.frame, motion.strands.points, look, face, view)


## Where its hands are in the space of the view from above, near and far.
func get_hands_above() -> PackedVector3Array:
	var solid := AboveSolid.new(motion.frame)
	return PackedVector3Array([solid.at[SideRig.HA] * _size, solid.at[SideRig.HA_B] * _size])


func paint_fx(pen: BeastPen, is_front: bool, base := Transform2D()) -> void:
	motion.fx.base = base
	if is_front and motion.fx.ink == null:
		SideTraces.paint_trail(pen.canvas, motion.trail, motion.weapon.trail_color)
	motion.fx.paint(pen.canvas, motion, is_front)
	motion.fx.base = Transform2D()
	pen.leave()
