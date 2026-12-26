class_name SideHeldPainter
extends RefCounted
## Small things a hand holds in everyday clips: the field "prop" of a pose
## names one, or 0 for none. The hand is the dress's to paint, over it.

## A bun has one bite less for every step above it, up to three.
enum { NONE, BOWL, BUN }

const _GLAZE := Color("d8d2c4")
const _GLAZE_DARK := Color("9d9187")
const _RIM := Color("5d7f94")
const _DOUGH := Color("fff4dc")
const _DOUGH_DARK := Color("d9b98c")
const _FOLD := Color("c79a68")


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var prop := roundi(s.v[SidePose.PROP])
	var hold := s.at[SideRig.HA].lerp(s.at[SideRig.FI], 0.7)
	if prop == BOWL:
		_paint_bowl(brush, hold + Vector2(2.4 * s.frame.face, -1.2))
	elif prop >= BUN:
		_paint_bun(brush, hold + Vector2(2.0 * s.frame.face, -1.8), s.frame.face, prop - BUN)


# A chip is broken out of its rim.
static func _paint_bowl(brush: SideBrush, at: Vector2) -> void:
	var bowl := SideBrush.shifted(SideOutline.read_shape("M-5.4-2.6L1.6-2.6L2.4-1.2L3.4-2.6L5.4-2.6Q4.8 2.6 0 2.8Q-4.8 2.6-5.4-2.6Z"), at)
	brush.add(bowl, _GLAZE)
	brush.shade_area(SideBrush.shifted(SideOutline.read_shape("M-6-3L-3-3Q-2 1.6 3 3L-6 4Z"), at), _GLAZE_DARK)
	brush.flush()
	if brush.is_plain:
		return
	brush.canvas.push_clip(bowl)
	brush.trim(PackedVector2Array([at + Vector2(-6.0, -1.0), at + Vector2(6.0, -1.0)]), _RIM, 0.8)
	brush.canvas.pop_clip(1)


static func _paint_bun(brush: SideBrush, at: Vector2, face: float, bites: int) -> void:
	const SIZE := Vector2(4.3, 3.44)
	const BITE: float = 1.65
	# What is left moves up between the fingers.
	at.x -= face * bites
	var bun := SideBrush.ellipse(at, SIZE)
	var edge := PackedVector2Array()
	if bites > 0:
		# Bitten off from the mouth's side, in the marks of teeth.
		for step: int in 13:
			edge.append(at + Vector2(face * (bites * BITE - SIZE.x + 1.1 * absf(sin(step * 0.785))), step * 0.83 - 5.0))
		brush.canvas.push_clip(edge + PackedVector2Array([at + Vector2(face * 12.0, 6.0), at + Vector2(face * 12.0, -6.0)]))
	brush.add(bun, _DOUGH)
	brush.shade_area(SideBrush.shifted(SideOutline.read_shape("M-6 .8Q0 2.6 6-.4L6 6L-6 6Z"), at), _DOUGH_DARK)
	brush.flush()
	if bites > 0:
		brush.canvas.pop_clip(1)
		brush.canvas.push_clip(bun)
		brush.trim(edge, SideBrush.INK, 1.3)
		brush.canvas.pop_clip(1)
	elif not brush.is_plain:
		brush.trim(SideBrush.shifted(SideOutline.read_shape("M-1.4-2Q0-.8 1.4-2"), at), _FOLD, 0.7)
