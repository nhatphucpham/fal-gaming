class_name SideHousewares
extends RefCounted
## Small things of an old household, painted for SideProps: a palm-leaf fan,
## incense, betel, a handkerchief, and needle and thread, which take both
## hands. `place` is the near hand, x running out of it.

const _LINE: float = 2.6
const _FAN := Color("e2bd7c")
const _FAN_LINE := Color("b58a4c")
const _FAN_HANDLE := Color("a8743f")
const _INCENSE := Color("c8553d")
const _EMBER := Color("ffd27a")
const _LEAF := Color("4d9a4e")
const _LEAF_LIGHT := Color("a5d47a")
const _NEEDLE := Color("f2f4f8")
const _THREAD := Color("d6393f")
const _CLOTH := Color("f3efe6")


static func paint_leaf_fan(brush: SideBrush, place: Transform2D, _use: float) -> void:
	brush.draw(SideBrush.limb(place * Vector2(-3.0, 0.0), place * Vector2(7.0, 0.0), 0.8, 0.8), _FAN_HANDLE, _LINE)
	brush.draw(SideBrush.blob(place * PackedVector2Array([Vector2(5.4, 0.0), Vector2(8.0, 4.8), Vector2(14.0, 6.4), Vector2(19.6, 3.6), Vector2(20.4, -2.0), Vector2(15.4, -6.0), Vector2(8.6, -4.8)])), _FAN, _LINE)
	for row: float in [-3.4, -1.2, 1.0, 3.4]:
		brush.trim(place * PackedVector2Array([Vector2(7.0, row * 0.3), Vector2(18.0, row)]), _FAN_LINE, 0.7)


# Upright whatever the hand does.
static func paint_incense(brush: SideBrush, place: Transform2D, _use: float) -> void:
	var hand := place.origin
	var face := signf(place.determinant())
	for row: float in [-0.9, 0.0, 0.9]:
		var stick := PackedVector2Array([hand + Vector2(row * 0.4, 0.0), hand + Vector2((2.4 + row * 1.3) * face, -16.0)])
		brush.line(stick, SideBrush.INK, 1.7)
		brush.line(stick, _INCENSE, 0.8)
		brush.fill(SideBrush.dot(stick[1], 0.9), _EMBER)


static func paint_betel(brush: SideBrush, place: Transform2D, _use: float) -> void:
	brush.draw(SideBrush.limb(place * Vector2(1.6, -1.0), place * Vector2(4.6, -0.4), 1.5, 1.2), _LEAF, 2.0)
	brush.trim(place * PackedVector2Array([Vector2(1.4, -1.2), Vector2(4.4, -0.6)]), _LEAF_LIGHT, 0.6)


static func paint_handkerchief(brush: SideBrush, place: Transform2D, _use: float) -> void:
	brush.draw(SideBrush.blob(place * PackedVector2Array([Vector2(0.6, -1.8), Vector2(4.4, -2.8), Vector2(6.0, 0.6), Vector2(3.6, 3.0), Vector2(0.4, 1.8)])), _CLOTH, 2.0)


## The needle is in the far hand, its thread in the near one; with USE it
## has gone through the eye.
static func paint_needle(brush: SideBrush, s: SideSubject) -> void:
	var face := s.frame.face
	var near := s.at[SideRig.HA] + Vector2(2.2 * face, -1.6)
	var far := s.at[SideRig.HA_B] + Vector2(2.4 * face, -1.6)
	var needle := PackedVector2Array([far + Vector2(0.0, 1.0), far + Vector2(0.0, -5.4)])
	brush.line(needle, SideBrush.INK, 1.7)
	brush.line(needle, _NEEDLE, 0.9)
	var end := near + Vector2(2.6 * face, -3.0)
	brush.trim(PackedVector2Array([end.lerp(far + Vector2(0.0, -4.6), s.v[SidePose.USE]), near]), _THREAD, 0.9)
	brush.trim(SideBrush.curve(PackedVector2Array([near, near + Vector2(-1.75 * face, 8.75), near + Vector2(-face, 17.0)])), _THREAD, 0.9)
