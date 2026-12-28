class_name SidePauperArm
extends RefCounted
## A thin arm, skin over bone, in a sleeve that is torn off or whole: one
## hose from shoulder to wrist with one band of shade, seen from anywhere.
## From front and back the forearm can be painted again over the body.

## How far down each sleeve goes, near then far arm, as places on the arm.
const _SLEEVES: Dictionary[SideLook.Outfit, Vector2] = {
	SideLook.Outfit.RAGS: Vector2(0.42, 1.34), SideLook.Outfit.HOMESPUN: Vector2(1.72, 1.72),
}
const _TEAR_SEEDS := Vector2i(21, 15)
const _BEND: float = 0.34
## Fingers open further than this are drawn as an easy hand.
const _OPEN: float = 0.25
## Where the forearm painted over the body starts.
const _FORE_FROM: float = 0.8
const LINE: float = 2.6

var side: int
var shoulder: Vector2
var elbow: Vector2
var wrist: Vector2
var hand: Vector2

var _brush: SideBrush
var _s: SideSubject
var _is_far: bool
var _is_torn: bool
var _tube: SideHose
var _sleeve_end: float


func _init(brush: SideBrush, subject: SideSubject, of_side: int, is_far: bool) -> void:
	_brush = brush
	_s = subject
	side = of_side
	_is_far = is_far
	shoulder = _s.joint(SideRig.SH, side)
	elbow = _s.joint(SideRig.EL, side)
	wrist = _s.joint(SideRig.WR, side)
	hand = _s.joint(SideRig.HA, side)
	_is_torn = _s.look.outfit == SideLook.Outfit.RAGS
	_sleeve_end = _SLEEVES[_s.look.outfit][side]
	_tube = SideHose.new(shoulder, elbow, wrist, _BEND)


## How far hand and wrist are nearer to us than the shoulder.
func get_lead() -> float:
	return (_s.get_lead(SideRig.SH, SideRig.HA, side) + _s.get_lead(SideRig.SH, SideRig.WR, side)) / 2.0


## Skin first, then the sleeve, so its edge has a line on the arm.
func paint() -> void:
	paint_skin()
	add_sleeve()
	_brush.flush(LINE)
	finish_sleeve()


func paint_skin() -> void:
	_brush.add(_tube.get_outline(0.0, 2.0, _skin_width), _get_skin())
	_brush.shade_area(_tube.get_shade(0.2, 2.0, _skin_width, 0.34), _get_color(SidePalette.SKIN_DARK))
	_brush.flush(LINE)
	if _s.is_full:
		# The hand is already there: no line between them.
		_brush.fill(SideBrush.limb(_tube.get_point(1.9), hand, 1.15, 1.2), _get_skin())


## Adds the sleeve to the brush's group.
func add_sleeve() -> void:
	var cloth := _get_cloth()
	var shade := _get_cloth_shade()
	for piece: PackedVector2Array in _get_sleeve(0.0):
		_brush.add(piece, cloth)
		_brush.shade_area(shade, _get_color(SidePalette.COAT_DARK))


## What goes on the painted sleeve: a hem, or a patch.
func finish_sleeve() -> void:
	if _s.is_plain:
		return
	var sleeve := _tube.get_outline(0.0, _sleeve_end - 0.13, _cloth_width)
	if not _is_torn:
		var at := _sleeve_end - 0.1
		var across := _tube.get_way(at).orthogonal() * _cloth_width(at)
		_brush.trim(PackedVector2Array([_tube.get_point(at) + across, _tube.get_point(at) - across]), _get_color(SidePalette.COAT_DARK), 0.8)
	elif _sleeve_end > 1.0:
		SideRags.sew(_brush, sleeve, _tube.get_point(0.58), _tube.get_way(0.58), Vector2(1.6, 2.0), SideRags.PATCHES[1].lerp(_s.colors[SidePalette.COAT_DARK], 0.4 if _is_far else 0.0))


## From elbow to hand once more, over the body: no line where it runs on
## from the upper arm.
func paint_fore() -> void:
	# Over a carried thing more of the arm shows, with its line.
	var from := 0.3 if SidePropHand.is_mine(_s, side) else _FORE_FROM
	var hidden := from + 0.14
	_brush.canvas.push_cut(_tube.get_outline(0.0, hidden, _cloth_width if _sleeve_end > 1.0 else _skin_width))
	var skin := _tube.get_outline(from, 2.0, _skin_width)
	_brush.ink(skin, LINE)
	_brush.canvas.pop_clip(1)
	_brush.fill(skin, _get_skin())
	_shade(skin, _tube.get_shade(0.2, 2.0, _skin_width, 0.34), SidePalette.SKIN_DARK)
	if _sleeve_end <= 1.0:
		return
	var cloth := _get_sleeve(from)
	_brush.canvas.push_cut(_tube.get_outline(0.0, hidden, _cloth_width))
	for piece: PackedVector2Array in cloth:
		_brush.ink(piece, LINE)
	_brush.canvas.pop_clip(1)
	for piece: PackedVector2Array in cloth:
		_brush.fill(piece, _get_cloth())
	for piece: PackedVector2Array in cloth:
		_shade(piece, _get_cloth_shade(), SidePalette.COAT_DARK)


## Everything that casts a shadow on the body.
func get_fore_shapes() -> Array[PackedVector2Array]:
	return [_tube.get_outline(1.0, 2.0, _cloth_width if _sleeve_end > 1.0 else _skin_width), SideBrush.limb(wrist, hand, 1.4, 1.9)]


## Upper arm and elbow, as the body's soft shade needs them.
func get_upper() -> PackedVector2Array:
	return _tube.get_outline(0.1, 1.2, _cloth_width)


func paint_hand() -> void:
	if SidePropHand.is_mine(_s, side):
		return
	var skin := _get_skin()
	var open := _s.v[SidePose.OPEN + side]
	if open <= _OPEN:
		_brush.add(SideBrush.limb(wrist, hand, 1.35, 2.0), skin)
		_brush.add(SideBrush.dot(hand, 2.25), skin)
		_brush.flush(LINE)
		_brush.fill(SideBrush.limb(_tube.get_point(1.9), hand, 1.15, 1.4), skin)
		return
	var tips := _s.joint(SideRig.FI, side)
	var along := (tips - hand).normalized()
	var way := _s.frame.face
	if _s.is_full:
		# Thumbs point to the body.
		way = signf(_s.at[SideRig.NECK].x - shoulder.x) * (1.0 if tips.y > wrist.y else -1.0)
	var thumb := (along * 0.54 - along.orthogonal() * -0.84 * way) * 2.7
	_brush.add(SideBrush.limb(hand, tips, 1.65, 1.1, 0.1), skin)
	_brush.add(SideBrush.limb(wrist, hand, 1.2, 1.5), skin)
	_brush.add(SideBrush.limb(hand, hand + thumb, 0.95, 0.7), skin)
	_brush.flush(LINE)
	_brush.fill(SideBrush.limb(_tube.get_point(1.9), hand, 1.15, 1.3), skin)
	# Gaps between bony fingers.
	var apart := along.orthogonal() * 0.45
	for gap: float in [-1.0, 1.0]:
		_brush.trim(PackedVector2Array([hand.lerp(tips, 0.75) + apart * gap, tips + along * 0.8 + apart * gap]), _s.colors[SidePalette.SKIN_DARK], 0.45)


func _shade(area: PackedVector2Array, shade: PackedVector2Array, color: int) -> void:
	if _s.is_plain:
		return
	_brush.canvas.push_clip(area)
	_brush.fill(shade, _get_color(color))
	_brush.canvas.pop_clip(1)


func _get_sleeve(from: float) -> Array[PackedVector2Array]:
	if not _is_torn:
		return [_tube.get_outline(from, _sleeve_end - 0.1, _cloth_width)]
	var way := _tube.get_way(_sleeve_end)
	return [_tube.get_outline(from, _sleeve_end - 0.13, _cloth_width), SideRags.tear(_tube.get_point(_sleeve_end), way, _cloth_width(_sleeve_end), _TEAR_SEEDS[side], 2.2)]


func _get_cloth_shade() -> PackedVector2Array:
	return _tube.get_shade(0.12, maxf(_sleeve_end + 0.2, 0.6), _cloth_width, 0.34)


# The far arm, and an arm reaching away from us, lie in the air's shade.
func _get_dimness() -> float:
	if _is_far:
		return 1.0
	return clampf(-_s.get_lead(SideRig.SH, SideRig.WR, side) / 24.0, 0.0, 0.8) if _s.is_full else 0.0


func _get_skin() -> Color:
	return _s.colors[SidePalette.SKIN].lerp(_s.colors[SidePalette.SKIN_FAR], _get_dimness())


func _get_cloth() -> Color:
	return _s.colors[SidePalette.COAT].lerp(_s.colors[SidePalette.COAT_FAR], _get_dimness())


func _get_color(id: int) -> Color:
	return _s.colors[id] if _s.is_plain else _s.colors[id].lerp(SideBrush.INK, _get_dimness() * 0.15)


static func _skin_width(t: float) -> float:
	return 1.9 - 0.2 * t if t < 1.0 else 1.7 - 0.45 * (t - 1.0)


static func _cloth_width(t: float) -> float:
	return 2.75 - 0.2 * t if t < 1.0 else 2.55 + 0.3 * (t - 1.0)
