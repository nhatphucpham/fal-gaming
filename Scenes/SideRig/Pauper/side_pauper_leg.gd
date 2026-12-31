class_name SidePauperLeg
extends RefCounted
## A stick of a leg in thin trousers, torn off at the shin or whole, a bare
## foot in a straw sandal. From front and back SidePauperHips joins two of
## them at the crotch.

const LINE: float = SidePauperArm.LINE
const _BEND: float = 0.25
## Where each trouser leg ends, near then far, as places on the leg.
const _CUFFS: Dictionary[SideLook.Outfit, Vector2] = {
	SideLook.Outfit.RAGS: Vector2(1.34, 1.66), SideLook.Outfit.HOMESPUN: Vector2(1.84, 1.84),
}
const _TEAR_SEEDS := Vector2i(3, 11)
## A shin leaning this far away from us hides behind its foot.
const _TUCKED: float = 9.0

var hip: Vector2
var knee: Vector2
var ankle: Vector2
## The trouser leg, what falls on it is clipped to it.
var trousers: PackedVector2Array
var shade: PackedVector2Array ## Its dark side.
var cloth: Color
var cloth_dark: Color

var _brush: SideBrush
var _s: SideSubject
var _side: int
var _deep: float
var _is_torn: bool
var _tube: SideHose
var _cuff: float


## `deep`: how far behind the other leg it is, 0..1.
func _init(brush: SideBrush, subject: SideSubject, side: int, deep: float) -> void:
	_brush = brush
	_s = subject
	_side = side
	_deep = deep
	hip = _s.joint(SideRig.HIP, side)
	knee = _s.joint(SideRig.KN, side)
	ankle = _s.joint(SideRig.AN, side)
	_is_torn = _s.look.outfit == SideLook.Outfit.RAGS
	_cuff = _CUFFS[_s.look.outfit][side]
	_tube = SideHose.new(hip, knee, ankle, _BEND)
	trousers = _tube.get_outline(0.0, _cuff - 0.11, _cloth_width)
	trousers = SideSeated.fill_leg(_s, trousers, side, _cloth_width(0.62))
	shade = _tube.get_shade(-0.1, _cuff + 0.25, _cloth_width, 0.38)
	cloth = _mix(SidePalette.PANTS, SidePalette.PANTS_FAR)
	cloth_dark = _mix(SidePalette.PANTS_DARK, SidePalette.PANTS_FAR_DARK)


## The middle of the thigh at the height `y`, and half its width.
func get_thigh_at(y: float) -> Vector2:
	var t := clampf((y - hip.y) / maxf(1.0, knee.y - hip.y), 0.0, 1.0)
	return Vector2(lerpf(hip.x, knee.x, t), _cloth_width(t))


func paint() -> void:
	var is_tucked := _s.is_front and _s.is_full and _s.get_lead(SideRig.AN, SideRig.KN, _side) > _TUCKED
	if is_tucked:
		_paint_foot()
	var skin := _mix(SidePalette.SKIN, SidePalette.SKIN_FAR)
	_brush.add(_tube.get_outline(1.0, 2.0, _bone_width), skin)
	_brush.shade_area(_tube.get_shade(1.0, 2.0, _bone_width, 0.3), _s.colors[SidePalette.SKIN_DARK])
	_brush.add(SideBrush.dot(ankle, 1.55), skin)
	_brush.flush(LINE)
	if not is_tucked:
		_paint_foot()
		# Shin and foot are one: no line across the ankle.
		_brush.fill(SideBrush.limb(knee.lerp(ankle, 0.88), ankle, 1.2, 1.3), skin)
	if _is_torn:
		_brush.add(SideRags.tear(_tube.get_point(_cuff), _tube.get_way(_cuff), _cloth_width(_cuff), _TEAR_SEEDS[_side], 2.4), cloth)
		_brush.shade_area(shade, cloth_dark)
	_brush.add(trousers, cloth)
	_brush.shade_area(shade, cloth_dark)
	_brush.flush(LINE)
	_paint_folds()
	if not _s.is_full:
		sew_patch()


func sew_patch() -> void:
	if not _is_torn:
		return
	var at := 0.82 if _side == SideRig.NEAR else 1.3
	var color := SideRags.PATCHES[0 if _side == SideRig.NEAR else 2].lerp(cloth_dark, _deep * 0.4)
	SideRags.sew(_brush, trousers, _tube.get_point(at), _tube.get_way(at), Vector2(1.9, 2.4), color)


func _paint_folds() -> void:
	if _s.is_plain:
		return
	var across := _tube.get_way(0.6).orthogonal()
	_brush.canvas.push_clip(trousers)
	_brush.trim(SideBrush.curve(PackedVector2Array([_tube.get_point(0.55) - across * 2.6, _tube.get_point(0.6), _tube.get_point(0.52) + across * 1.2])), cloth_dark, 0.7)
	_brush.canvas.pop_clip(1)
	if not _is_torn:
		var hem := _tube.get_way(_cuff - 0.06).orthogonal() * _cloth_width(_cuff)
		_brush.trim(PackedVector2Array([_tube.get_point(_cuff - 0.06) - hem, _tube.get_point(_cuff - 0.06) + hem]), cloth_dark, 0.8)


func _paint_foot() -> void:
	if _s.is_full:
		_paint_foot_ahead()
	else:
		_paint_foot_side()


func _paint_foot_side() -> void:
	# Along the sole and down to it, each one long at the body's own size.
	var place := Transform2D((_s.joint(SideRig.TOE, _side) - ankle) / _s.frame.body.foot, (_s.joint(SideRig.SOLE, _side) - ankle) / _s.frame.body.ankle, ankle)
	var foot := SideBrush.blob(place * PackedVector2Array([Vector2(-1.5, -0.8), Vector2(-2.4, 1.2), Vector2(-1.9, 2.4), Vector2(3.0, 2.4), Vector2(6.8, 2.4), Vector2(7.2, 1.3), Vector2(4.0, 0.2), Vector2(1.5, -1.0)]))
	var sole := SideBrush.limb(place * Vector2(-1.9, 2.7), place * Vector2(6.7, 2.7), 0.7, 0.7)
	_paint_sandal(foot, sole, place * PackedVector2Array([Vector2(-5.0, 1.0), Vector2(1.0, 1.4), Vector2(9.0, 1.7), Vector2(9.0, 5.0), Vector2(-5.0, 5.0)]),
		place * PackedVector2Array([Vector2(4.6, 2.4), Vector2(2.6, 0.0), Vector2(-1.8, 1.4)]))


# Seen along its length it is as wide as it is high.
func _paint_foot_ahead() -> void:
	var toe := _s.joint(SideRig.TOE, _side)
	var sole := _s.joint(SideRig.SOLE, _side)
	var low := maxf(ankle.y + 2.0, toe.y + 0.6) if _s.is_front else maxf(ankle.y + 1.6, sole.y - 0.8)
	var half := 2.7 if _s.is_front else 2.3
	var middle := (ankle.y + low) / 2.0
	var x := ankle.x
	if _s.is_back and toe.y - sole.y > 1.4:
		# The heel is up: the sandal's sole shows under it.
		_brush.draw(SideBrush.limb(Vector2(x, low + 0.8), Vector2(x, toe.y - 0.2), 2.0, 2.2), _s.colors[SidePalette.SOLE_FAR], LINE)
	var foot := SideBrush.blob(PackedVector2Array([Vector2(x - 1.3, ankle.y - 0.8), Vector2(x - half * 0.8, middle), Vector2(x - half, low + 0.4), Vector2(x - half * 0.7, low + 1.4),
		Vector2(x + half * 0.7, low + 1.4), Vector2(x + half, low + 0.4), Vector2(x + half * 0.8, middle), Vector2(x + 1.3, ankle.y - 0.8)]))
	var bow := 0.5 if _s.is_front else -1.2
	_paint_sandal(foot, SideBrush.limb(Vector2(x - half * 0.8, low + 1.5), Vector2(x + half * 0.8, low + 1.5), 0.8, 0.8),
		PackedVector2Array([Vector2(x - 6.0, ankle.y - 2.0), Vector2(x - half * 0.4, ankle.y - 2.0), Vector2(x - half * 0.5, low + 3.0), Vector2(x - 6.0, low + 3.0)]),
		SideBrush.curve(PackedVector2Array([Vector2(x - half, low - 0.8), Vector2(x, low + bow), Vector2(x + half, low - 0.8)])))


func _paint_sandal(foot: PackedVector2Array, sole: PackedVector2Array, shade: PackedVector2Array, strap: PackedVector2Array) -> void:
	_brush.add(sole, _mix(SidePalette.SOLE, SidePalette.SOLE_FAR))
	_brush.add(foot, _mix(SidePalette.SKIN, SidePalette.SKIN_FAR))
	_brush.shade_area(shade, _s.colors[SidePalette.SKIN_DARK])
	_brush.flush(LINE)
	if _s.is_plain:
		return
	_brush.canvas.push_clip(foot)
	_brush.trim(strap, _s.colors[SidePalette.SOLE_FAR], 1.1)
	_brush.canvas.pop_clip(1)
	_brush.fill(sole, _mix(SidePalette.SOLE, SidePalette.SOLE_FAR))


func _mix(id: int, far_id: int) -> Color:
	return _s.colors[id].lerp(_s.colors[far_id], _deep)


static func _cloth_width(t: float) -> float:
	return 3.7 - 0.6 * t if t < 1.0 else 3.1


static func _bone_width(t: float) -> float:
	return 2.0 - 0.6 * (t - 1.0)
