class_name SidePauperHead
extends RefCounted
## The head of a man worn out by hunger: hollow cheeks under high bones,
## sunken eyes, stubble, matted hair, pinned up with a splint of bamboo when
## it is long enough. Outlines are drawn around the neck's top, looking
## right, as in SideManHead; SidePauperFace adds what the face shows.

const SIZE: float = 0.92
const _FACE := "M9.2-20Q11.2-17.4 10.6-14.4Q10.1-13.2 10.8-12L13-8.8Q13.2-7.6 11.4-7.5Q11.9-6.6 11-5.9Q11.7-5 10.6-4.2Q11.3-1.7 9.3-.6Q6.8 .3 4.8-1.2Q2-4.2-2.4-6L-5-10L-4-21Z"
const _FACE_FRONT := "M-9.4-19Q-10.4-12.4-8.8-9.4Q-7.6-7.6-6.8-4.8Q-4.6-.2 0 .3Q4.6-.2 6.8-4.8Q7.6-7.6 8.8-9.4Q10.4-12.4 9.4-19Z"
## Matted hair: from the side, behind and before; then a shaved scalp.
const _MATTED: Array[String] = [
	"M10.4-16.6Q11-21.6 7-24.2L4.6-24.6Q1-27-3.4-26Q-9.6-24.6-11-18Q-12-11.4-9.8-6L-8.2-8L-7.2-4.4L-5.4-7.4L-4.2-5.6Q-4.4-9-3.6-11.6L-2-8.6L-1.2-13.6Q1-16.4 3.2-17.4L4-14.4L6.2-18L8.6-15.2Z",
	"M0-26Q-9.4-26.2-10.8-17.6Q-11.4-10.6-8.6-6.4L-7-8L-5.6-4.6L-3.4-6.8L-1-4L1.6-6.8L3.4-4.4L5.6-7L7.4-5.4L8.6-7Q11.4-10.6 10.8-17.6Q9.4-26.2 0-26Z",
	"M0-26Q-9.4-26.4-10.8-17.6Q-11.6-12-10.2-6.6L-8.9-9.6L-8.6-14Q-7-16.6-5-18.4L-4.4-15L-2.4-18.8L-.6-16.8L1.4-19.2L3.4-14.4L5-18.6Q7.6-16.6 8.6-13.6L8.9-9L10.2-5.6Q11.6-12 10.8-17.6Q9.4-26.4 0-26Z",
]
const _BALD: Array[String] = [
	"M9.8-15.8Q10.8-21.4 6-24Q1-26-3.6-24.8Q-9.6-23-10.4-16.6Q-10.8-10.6-8.4-6.4L-5.2-5.4L-4-10L-1-13.6Z",
	"M0-24.8Q-9.4-24.8-10.4-17Q-10.8-10.4-8-6.2Q0-3.4 8-6.2Q10.8-10.4 10.4-17Q9.4-24.8 0-24.8Z",
	"M0-24.8Q-9.2-24.8-9.9-16Q0-19.4 9.9-16Q9.2-24.8 0-24.8Z",
]
const _GOATEE := "M3.4-2.2Q6-4 8.4-3.4L10.8-3.6Q11.8-1 10.8 2.2L9.4 6.4L8.2 3.8L7 5.4L6 2Q4.4 .4 3.4-2.2Z"
const _GOATEE_FRONT := "M-5.4-3.4Q-2.6-4 0-1.6Q2.6-4 5.4-3.4Q4.2 .4 2.4 2.4L1.4 6L.2 3.8L-1 6.4L-2 2.8Q-4.4 .4-5.4-3.4Z"
## What this head wears for a cut that is not its own.
const _LIKE: Dictionary[SideLook.Hair, SideLook.Hair] = {SideLook.Hair.SHORT: SideLook.Hair.CROPPED, SideLook.Hair.BUN: SideLook.Hair.TOPKNOT}
const _LINE: float = 2.8
const _WISP: float = 1.1


static func paint(brush: SideBrush, s: SideSubject) -> void:
	var turn := s.frame.head_turn if s.is_side else s.frame.head_facing
	var place := Transform2D(0.0, Vector2(s.frame.face, 1.0), 0.0, s.at[SideRig.NECK] + Vector2(2.2 * s.frame.cosine, 0.0)) * Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2(SIZE, SIZE), 0.0, Vector2(0.0, 0.6))
	brush.canvas.transform = brush.place * place
	if s.is_side:
		_paint_profile(brush, s)
	elif s.is_back:
		_paint_back(brush, s)
	else:
		_paint_front(brush, s)
	brush.canvas.transform = brush.place


static func _get_cut(s: SideSubject) -> SideLook.Hair:
	return _LIKE.get(s.look.hair, s.look.hair)


static func _is_bald(s: SideSubject) -> bool:
	return _get_cut(s) == SideLook.Hair.SHAVED


static func _get_hair(s: SideSubject, view: int) -> PackedVector2Array:
	return SideOutline.read_shape((_BALD if _is_bald(s) else _MATTED)[view])


static func _fill(brush: SideBrush, path: String, color: Color) -> void:
	brush.fill(SideOutline.read_shape(path), color)


static func _streak(brush: SideBrush, path: String, color: Color, width: float) -> void:
	for part: PackedVector2Array in SideOutline.read(path):
		brush.trim(part, color, width)


static func _fill_hair(brush: SideBrush, s: SideSubject, view: int, streaks: String) -> void:
	brush.fill(_get_hair(s, view), s.colors[SidePalette.SKIN if _is_bald(s) else SidePalette.HAIR])
	_streak(brush, streaks, s.colors[SidePalette.SKIN_LIGHT if _is_bald(s) else SidePalette.HAIR_LIGHT], 0.9)


# Strands that stand off, and the knot with its splint of bamboo.
static func _paint_knot(brush: SideBrush, s: SideSubject, at: Vector2, wisps: String) -> void:
	if _is_bald(s):
		return
	_streak(brush, wisps, SideBrush.INK, _WISP)
	if _get_cut(s) != SideLook.Hair.TOPKNOT:
		return
	var splint := PackedVector2Array([at + Vector2(-6.0, 1.8), at + Vector2(6.0, -1.6)])
	var knot := SideBrush.ellipse(at, Vector2(3.7, 3.0))
	brush.line(splint, SideBrush.INK, 2.8)
	brush.ink(knot, _LINE)
	brush.line(splint, s.colors[SidePalette.SOLE], 1.2)
	brush.fill(knot, s.colors[SidePalette.HAIR])
	brush.trim(SideBrush.curve(PackedVector2Array([at + Vector2(-1.8, -0.4), at + Vector2(-0.3, -1.6), at + Vector2(1.6, -1.2)])), s.colors[SidePalette.HAIR_LIGHT], 0.8)
	var tie := SideBrush.ellipse(at + Vector2(0.4, 2.9), Vector2(2.7, 1.0))
	brush.ink(tie, 1.6)
	brush.fill(tie, s.colors[SidePalette.RIBBON])


# A rag round the head; its ends are strands.
static func _paint_band(brush: SideBrush, s: SideSubject, path: String) -> void:
	if not s.look.has_headband:
		return
	var line := SideOutline.read_shape(path)
	brush.line(line, SideBrush.INK, 4.6)
	brush.line(line, s.colors[SidePalette.RIBBON], 2.6)


static func _paint_profile(brush: SideBrush, s: SideSubject) -> void:
	_paint_knot(brush, s, Vector2(-4.6, -28.0), "M-10-20L-13-21.6M-10.6-14L-13.4-13.6M3-25L5.4-28")
	var face := SideOutline.read_shape(_FACE)
	brush.ink(face, _LINE)
	brush.ink(_get_hair(s, 0), _LINE)
	if s.look.has_beard:
		brush.ink(SideOutline.read_shape(_GOATEE), 2.0)
	brush.fill(face, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		_shade_profile(brush, s, face)
		SidePauperFace.paint_profile(brush, s)
	if s.look.has_beard:
		_fill(brush, _GOATEE, s.colors[SidePalette.HAIR])
	_fill_hair(brush, s, 0, "M-8-19.6Q-5-23.4 0-23.4M-9.4-12Q-9.8-15-8.8-17.4M5.4-23.2Q8-21.4 8.6-19")
	_paint_ear(brush, s)
	_paint_band(brush, s, "M-11-14.6Q0-15 10.6-17.8")


static func _shade_profile(brush: SideBrush, s: SideSubject, face: PackedVector2Array) -> void:
	var dark := s.colors[SidePalette.SKIN_DARK]
	brush.canvas.push_clip(face)
	_fill(brush, "M-6-22L12-22L11.6-15Q5-14-.4-12.6L-1-5Z", dark)
	_fill(brush, "M-4-7Q2-4.4 5.6-3Q8.4-2.2 11.4-3.4L11 2L-4 2Z", s.colors[SidePalette.STUBBLE])
	_fill(brush, "M-1.4-13.6Q5-13.4 11-14.6L14-8Q11-6.6 8.6-7.4Q4-9.4-.8-8.8Z", s.colors[SidePalette.SKIN])
	# The hollow below the cheekbone.
	_fill(brush, "M-1.6-8Q3-8.2 6-6.4Q6.6-5.4 6.2-4.2Q3.4-6-1.6-5.6Z", s.colors[SidePalette.SKIN].lerp(dark, 0.62))
	_streak(brush, "M1.4-9.5Q3.8-9.7 6-8.3", s.colors[SidePalette.SKIN_LIGHT], 0.8)
	brush.canvas.pop_clip(1)
	_streak(brush, "M12.4-7.7Q11.6-7.2 11-7.8", dark, 0.7)
	_paint_stubble(brush, s, [Vector2(3.6, -2.4), Vector2(5.2, -1.6), Vector2(6.6, -2.6), Vector2(8.2, -1.2), Vector2(9.6, -2.2)])


static func _paint_stubble(brush: SideBrush, s: SideSubject, dots: Array[Vector2]) -> void:
	if s.look.has_beard:
		return
	for at: Vector2 in dots:
		brush.trim(PackedVector2Array([at, at + Vector2(0.2, 0.7)]), s.colors[SidePalette.HAIR], 0.45)


# Only the rim at the hair has a line; the cheek runs into the ear.
static func _paint_ear(brush: SideBrush, s: SideSubject) -> void:
	if s.is_plain:
		return
	var dark := s.colors[SidePalette.SKIN_DARK]
	_streak(brush, "M-2.4-12.4Q-4.4-12.4-4.5-10.2Q-4.4-8-3-7.7", SideBrush.INK, 1.7)
	brush.fill(SideBrush.ellipse(Vector2(-2.6, -10.0), Vector2(1.7, 2.3), 0.15), s.colors[SidePalette.SKIN])
	_streak(brush, "M-3.4-10.9Q-2.2-10.5-2.9-9.1", dark, 0.7)
	_streak(brush, "M-2.6-7.9Q-1.6-8.2-1.2-9.4", dark, 0.8)


static func _paint_front(brush: SideBrush, s: SideSubject) -> void:
	_paint_knot(brush, s, Vector2(1.4, -28.0), "M-9-22L-11.6-24.4M10-20L12.6-21.4M-10.6-12L-12.6-10.4")
	var face := SideOutline.read_shape(_FACE_FRONT)
	brush.ink(face, _LINE)
	brush.ink(_get_hair(s, 2), _LINE)
	_paint_ears(brush, s, 9.6)
	if s.look.has_beard:
		brush.ink(SideOutline.read_shape(_GOATEE_FRONT), 2.0)
	brush.fill(face, s.colors[SidePalette.SKIN])
	if not s.is_plain:
		_shade_front(brush, s, face)
	if s.look.has_beard:
		_fill(brush, _GOATEE_FRONT, s.colors[SidePalette.HAIR])
	if not s.is_plain:
		SidePauperFace.paint_front(brush, s)
	_fill_hair(brush, s, 2, "M-7-20.4Q-5-23.4-1-23.8M3.6-23.4Q6.8-22 8-19")
	_paint_band(brush, s, "M-10.4-16.6Q0-13.6 10.4-16.6")


static func _shade_front(brush: SideBrush, s: SideSubject, face: PackedVector2Array) -> void:
	var dark := s.colors[SidePalette.SKIN_DARK]
	brush.canvas.push_clip(face)
	_fill(brush, "M-12-22L12-22L10-15Q0-16-9.4-13.6Z", dark)
	_fill(brush, "M-8-5.6Q0-1.6 8-5.6L7 2L-7 2Z", s.colors[SidePalette.STUBBLE])
	_fill(brush, "M-9.4-9.4Q-6.4-8.2-5-5.4Q-5.4-3.4-6.4-2.6L-10-6Z", dark)
	_fill(brush, "M9.4-9Q7.4-8.2 6.2-5.6Q6.2-4 6.6-3L10-6Z", dark)
	_streak(brush, "M-7.4-9.3Q-5.4-9-4.2-7.8M7.4-9.3Q5.6-9 4.6-8", s.colors[SidePalette.SKIN_LIGHT], 0.8)
	brush.canvas.pop_clip(1)
	_paint_stubble(brush, s, [Vector2(-3.4, -1.8), Vector2(-1.8, -1.0), Vector2(0.0, -1.4), Vector2(1.6, -0.8), Vector2(3.2, -1.8)])


static func _paint_ears(brush: SideBrush, s: SideSubject, apart: float) -> void:
	for side: float in [-1.0, 1.0]:
		var ear := SideBrush.ellipse(Vector2(side * apart, -10.4), Vector2(1.6, 2.3))
		brush.ink(ear, _LINE)
		brush.fill(ear, s.colors[SidePalette.SKIN])


static func _paint_back(brush: SideBrush, s: SideSubject) -> void:
	_paint_knot(brush, s, Vector2(-1.4, -28.0), "M9-22L11.6-24.4M-10-20L-12.6-21.4M10.6-12L12.6-10.4")
	brush.ink(_get_hair(s, 1), _LINE)
	_paint_ears(brush, s, 10.2)
	_fill_hair(brush, s, 1, "M-7.6-19Q-5.6-22.6-2.4-23.2M7.6-19Q5.6-22.6 2.6-23.2" if _is_bald(s) else "M-7.6-19Q-5.6-22.6-2.4-23.2M7.6-19Q5.6-22.6 2.6-23.2M-6.4-10Q-5.6-8-4.6-7M5.6-11Q5-8.6 4-7.4M0-22Q.6-16 0-10")
	_paint_band(brush, s, "M-10.6-15.4Q0-12 10.6-15.4")
